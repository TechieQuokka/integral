module Odo.Integrate
  ( distance
  , duration
  ) where

import Data.List (foldl')
import Odo.Types

-- | Trapezoidal integration of speed over time.
distance :: [Sample] -> Meters
distance xs = Meters (foldl' (+) 0 (zipWith area xs (drop 1 xs)))
  where
    area (Sample (Seconds t0) v0) (Sample (Seconds t1) v1) =
      (toMs v0 + toMs v1) / 2 * (t1 - t0)
    toMs (Kmh v) = v / 3.6

-- | Time between the first and the last sample.
duration :: [Sample] -> Seconds
duration []           = Seconds 0
duration xs@(x : _)   = Seconds (secs (last xs) - secs x)
  where
    secs s = let Seconds t = time s in t
