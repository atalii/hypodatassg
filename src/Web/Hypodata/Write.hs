{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

module Web.Hypodata.Write (writeSite) where

import CMark (commonmarkToNode, nodeToHtml)
import Data.FileEmbed (embedStringFile, makeRelativeToProject)
import Data.String (IsString (fromString))
import Data.Text (Text, append, pack, replace, toLower, unpack)
import qualified Data.Text as T
import qualified Data.Text.IO.Utf8 as TIO
import Data.Text.Lazy (toStrict)
import Language.Haskell.TH.Syntax (addDependentFile)
import System.Directory (createDirectory, doesDirectoryExist)
import qualified Text.Blaze.Html.Renderer.Text as BR
import Text.Blaze.Html5 ((!))
import qualified Text.Blaze.Html5 as B
import Text.Blaze.Html5.Attributes
import Web.Hypodata.SSG (Body, Footer, Page, PageData (_author, _date, _title), Site (..))

writeSite :: String -> Site -> IO ()
writeSite _ Site {_idx = Nothing} = fail "index.md is required."
writeSite d site = ensureDir d >> writeStyles >> writeSite'
  where
    writeSite' = writeIndex (nameFor d "index") site >> mapM_ (writePage d) (_pages site)
    writeStyles = writeFile (d ++ "/styles.css") styles

    styles :: String
    styles = $(addDependentFile "static/styles.css" >> makeRelativeToProject "static/styles.css" >>= embedStringFile)

writeIndex :: String -> Site -> IO ()
writeIndex t s = writer (_idx s)
  where
    writer (Just (p, f, b)) = TIO.writeFile t (template p [b, links] (Just f))
    writer Nothing = return ()

    -- Kind of evil. TODO: sanitize :).
    links = commonmarkToNode [] $ foldMap mkLink (_pages s)
    mkLink :: Page -> Text
    mkLink (pd, _) =
      T.concat
        ["+ [", _title pd, "](<", pack (nameFor "" (unpack $ _title pd)), ">)\n"]

writePage :: String -> Page -> IO ()
writePage d (p, b) = TIO.writeFile ((nameFor d . unpack . _title) p) (template p [b] Nothing)

template :: PageData -> [Body] -> Maybe Footer -> Text
template pd bs _ = toStrict $ BR.renderHtml $ B.docTypeHtml $ B.toHtml $ h <> b
  where
    h = B.head $ do
      B.meta ! charset "UTF-8"
      B.meta ! name "viewport" ! content "width=device-width"
      B.meta ! name "author" ! content (fromString $ unpack $ _author pd)
      B.link ! rel "stylesheet" ! href "/styles.css"
      B.title $ B.toMarkup $ _title pd
    b =
      B.body $ B.main $ do
        B.header $ do
          B.toHtml $ B.a ! href "/" $ B.toHtml ("/index" :: String)
          B.div ! class_ "meta" $ do
            B.div ! class_ "title" $ B.toHtml $ _title pd
            B.div $ B.toHtml $ maybe "" (`append` ". ") (_date pd) `append` _author pd
        foldMap (B.div . B.preEscapedToHtml . nodeToHtml []) bs

ensureDir :: String -> IO ()
ensureDir f =
  doesDirectoryExist f >>= \case
    False -> createDirectory f
    True -> fail $ "Cannot export to extant directory: " ++ f

nameFor :: String -> String -> String
nameFor d = (++ ".html") . ((d ++ "/") ++) . unpack . replace "." "-" . replace "/" "-" . toLower . pack
