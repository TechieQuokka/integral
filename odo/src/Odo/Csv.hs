module Odo.Csv
  ( ParseError (..)
  , parse
  ) where

import Control.Monad (foldM)
import Data.Char (isSpace)
import Data.List (dropWhileEnd)
import Odo.Types
import Text.Read (readMaybe)

data ParseError = ParseError
  { errorLine    :: Int
  , errorMessage :: String
  } deriving (Eq, Show)

header :: String
header = "time_s,speed_kmh"

parse :: String -> Either ParseError [Sample]
parse input =
  case zip [1 ..] (map stripCR (lines input)) of
    [] -> Left (badHeader "")
    (_, h) : rows
      | h /= header -> Left (badHeader h)
      | otherwise -> do
          samples <- reverse <$> foldM step [] (filter (not . blank . snd) rows)
          if length samples < 2
            then Left (ParseError 1 "at least 2 samples are required")
            else Right samples
  where
    badHeader found =
      ParseError 1 ("invalid header\n  expected: " ++ header ++ "\n  found:    " ++ found)
    blank = all isSpace
    stripCR = dropWhileEnd (== '\r')

-- Accumulates samples in reverse order.
step :: [Sample] -> (Int, String) -> Either ParseError [Sample]
step acc (n, row) =
  case break (== ',') row of
    (a, ',' : b) | ',' `notElem` b -> do
      t <- number "time_s" a
      v <- number "speed_kmh" b
      if v < 0
        then err ("speed_kmh must be non-negative, got " ++ show b)
        else case acc of
          Sample (Seconds prev) _ : _ | t <= prev ->
            err ("time_s must be strictly increasing, got " ++ show a)
          _ -> Right (Sample (Seconds t) (Kmh v) : acc)
    _ -> err "expected exactly 2 columns"
  where
    err = Left . ParseError n
    number name raw =
      case readMaybe raw :: Maybe Double of
        Just x | not (isNaN x || isInfinite x) -> Right x
        _ -> err ("invalid " ++ name ++ " " ++ show raw)
