module Odo.Report
  ( render
  ) where

import Odo.Integrate
import Odo.Types
import Text.Printf (printf)

render :: [Sample] -> String
render xs =
  unlines
    [ "samples   " ++ show (length xs)
    , printf "duration  %.3f s" secs
    , printf "distance  %.3f km" (meters / 1000)
    ]
  where
    Seconds secs  = duration xs
    Meters meters = distance xs
