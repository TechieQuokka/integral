module Odo.Cli
  ( Command (..)
  , parseArgs
  , help
  , versionLine
  ) where

import Data.Version (showVersion)
import Paths_odo (version)

data Command
  = Run FilePath
  | Help
  | Version
  deriving (Eq, Show)

parseArgs :: [String] -> Either String Command
parseArgs args = case args of
  ["-h"]        -> Right Help
  ["--help"]    -> Right Help
  ["-v"]        -> Right Version
  ["--version"] -> Right Version
  []            -> Left "missing FILE"
  [f@('-' : _)] -> Left ("unknown option " ++ show f)
  [f]           -> Right (Run f)
  _             -> Left "too many arguments"

versionLine :: String
versionLine = "odo " ++ showVersion version

help :: String
help =
  unlines
    [ versionLine ++ " - compute distance traveled from speed samples"
    , ""
    , "USAGE"
    , "  odo FILE"
    , ""
    , "ARGUMENTS"
    , "  FILE             CSV file (time_s,speed_kmh)"
    , ""
    , "OPTIONS"
    , "  -h, --help       Show this help"
    , "  -v, --version    Show version"
    ]
