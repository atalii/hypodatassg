module Main (main) where

import Options.Applicative (ParserInfo, execParser, help, helper, info, metavar, progDesc, strArgument, (<**>))
import Web.Hypodata.Read (readSite)
import Web.Hypodata.Write (writeSite)

cmdLineParser :: ParserInfo (String, String)
cmdLineParser = info (opts <**> helper) infs
  where
    infs = progDesc "Invoke the Pacific Northwest Hypodata Unlimited Static Site Generator."
    opts = liftA2 (,) target output

    target =
      strArgument
        (help "Path of the input directory." <> metavar "input")
    output =
      strArgument
        (help "Path of the output directory." <> metavar "output")

main :: IO ()
main = do
  (input, output) <- execParser cmdLineParser
  readSite input >>= writeSite output
