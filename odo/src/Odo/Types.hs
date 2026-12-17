module Odo.Types
  ( Seconds (..)
  , Kmh (..)
  , Meters (..)
  , Sample (..)
  ) where

newtype Seconds = Seconds Double deriving (Eq, Ord, Show)

newtype Kmh = Kmh Double deriving (Eq, Ord, Show)

newtype Meters = Meters Double deriving (Eq, Ord, Show)

data Sample = Sample
  { time  :: !Seconds
  , speed :: !Kmh
  } deriving (Eq, Show)
