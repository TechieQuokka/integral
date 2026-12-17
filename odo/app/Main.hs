module Main (main) where

import Control.Exception (evaluate, try)
import Odo.Cli
import Odo.Csv
import Odo.Report
import System.Environment (getArgs)
import System.Exit (ExitCode (..), exitWith)
import System.IO (hPutStrLn, stderr)
import System.IO.Error (ioeGetErrorString, isDoesNotExistError)

main :: IO ()
main = do
  args <- getArgs
  case parseArgs args of
    Left msg         -> failWith 2 (msg ++ "\nTry 'odo --help'")
    Right Help       -> putStr help
    Right Version    -> putStrLn versionLine
    Right (Run path) -> run path

run :: FilePath -> IO ()
run path = do
  result <- try (readFile path >>= \s -> evaluate (length s) >> pure s)
  case result of
    Left e
      | isDoesNotExistError e -> failWith 1 (path ++ ": file not found")
      | otherwise             -> failWith 1 (path ++ ": " ++ ioeGetErrorString e)
    Right contents ->
      case parse contents of
        Left (ParseError n msg) -> failWith 1 (path ++ ":" ++ show n ++ ": " ++ msg)
        Right samples           -> putStr (render samples)

failWith :: Int -> String -> IO a
failWith code msg = do
  hPutStrLn stderr ("odo: " ++ msg)
  exitWith (ExitFailure code)
