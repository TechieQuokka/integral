module Main (main) where

import Control.Monad (unless)
import Odo.Csv
import Odo.Integrate
import Odo.Types
import System.Exit (exitFailure)

s :: Double -> Double -> Sample
s t v = Sample (Seconds t) (Kmh v)

meters :: [Sample] -> Double
meters xs = let Meters m = distance xs in m

near :: Double -> Double -> Bool
near a b = abs (a - b) < 1e-9

failsAt :: Int -> String -> Bool
failsAt n input = either ((== n) . errorLine) (const False) (parse input)

main :: IO ()
main = do
  let h = "time_s,speed_kmh\n"
      tests =
        [ ("constant 100 km/h for 36 s", near 1000 (meters [s 0 100, s 36 100]))
        , ("linear 0 -> 72 km/h in 10 s", near 100 (meters [s 0 0, s 10 72]))
        , ("standing still", near 0 (meters [s 0 0, s 5 0]))
        , ("uneven intervals", near 30 (meters [s 0 36, s 1 36, s 3 36]))
        , ("duration", duration [s 2 0, s 7.5 0] == Seconds 5.5)
        , ("valid csv", parse (h ++ "0,0\n1,7\n") == Right [s 0 0, s 1 7])
        , ("CRLF", parse "time_s,speed_kmh\r\n0,0\r\n1,7\r\n" == Right [s 0 0, s 1 7])
        , ("invalid header", failsAt 1 "frame,speed\n0,0\n1,7\n")
        , ("invalid number", failsAt 3 (h ++ "0,0\n1,abc\n"))
        , ("negative speed", failsAt 3 (h ++ "0,0\n1,-7\n"))
        , ("time not increasing", failsAt 3 (h ++ "1,0\n1,7\n"))
        , ("too few samples", failsAt 1 (h ++ "0,0\n"))
        ]
  mapM_ (\(name, ok) -> putStrLn ((if ok then "  ok    " else "  FAIL  ") ++ name)) tests
  unless (all snd tests) exitFailure
