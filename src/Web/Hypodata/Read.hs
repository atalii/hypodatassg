module Web.Hypodata.Read (readSite) where

import Control.Applicative (Alternative (empty), (<|>))
import Data.Foldable (foldlM)
import qualified Data.Text.IO.Utf8 as TIO
import System.Directory (listDirectory)
import System.FilePath (takeFileName)
import Web.Hypodata.Parsing (ingestIndex, ingestPage)
import Web.Hypodata.SSG (Site (..))

readSite :: String -> IO Site
readSite d = listDirectory d >>= mapM (readF . (d ++)) >>= collect

readF :: String -> IO Site
readF fname = do
  let isIndex = takeFileName fname == "index.md"
  b <- TIO.readFile fname
  i <- failEither $ ingestIndex fname b
  p <- failEither $ ingestPage fname b
  return $ Site (i `when` isIndex) (p `when` not isIndex)

failEither :: Either String a -> IO a
failEither = either fail return

when :: (Alternative a) => b -> Bool -> a b
when b True = pure b
when _ False = empty

collect :: [Site] -> IO Site
collect (x : xs) = foldlM merge x xs
collect _ = fail "Site without pages? Body without organs?"

merge :: Site -> Site -> IO Site
merge Site {_idx = Just _, _pages = _} Site {_idx = Just _, _pages = _} = fail "Two indices?? Unbecoming greed."
-- optics would clean this up...
merge Site {_idx = li, _pages = lps} Site {_idx = ri, _pages = rps} = return Site {_idx = li <|> ri, _pages = lps ++ rps}
