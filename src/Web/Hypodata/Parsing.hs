{-# LANGUAGE OverloadedStrings #-}

module Web.Hypodata.Parsing (ingestIndex, ingestPage) where

import CMark (commonmarkToNode)
import Control.Monad (liftM2)
import Data.Bifunctor (Bifunctor (first))
import Data.Text (Text, pack, strip, unpack)
import Text.Parsec (anyToken, char, many, many1, noneOf, runParser, string)
import Text.Parsec.Text (Parser)
import Web.Hypodata.SSG (PageData (PageData))
import qualified Web.Hypodata.SSG as SSG

type Key = Text

type Value = Text

ingestIndex :: String -> Text -> Either String SSG.Index
ingestIndex = run indexParser

ingestPage :: String -> Text -> Either String SSG.Page
ingestPage = run pageParser

run :: Parser a -> String -> Text -> Either String a
run p fname v = first show (runParser p () fname v)

indexParser :: Parser SSG.Index
indexParser = parseHeader >>= extractIndex

pageParser :: Parser SSG.Page
pageParser = parseHeader >>= extractPage

extractPage :: [(Key, Value)] -> Parser SSG.Page
extractPage kvs = liftA2 (,) (pageData kvs) (commonmarkToNode [] <$> rest)

extractIndex :: [(Key, Value)] -> Parser SSG.Index
extractIndex kvs = do
  p <- pageData kvs
  let f = commonmarkToNode [] <$> lookup "footer" kvs
  r <- commonmarkToNode [] <$> rest
  return (p, f, r)

pageData :: [(Key, Value)] -> Parser PageData
pageData kvs = do
  t <- requireP "title" kvs
  a <- requireP "author" kvs
  let d = lookup "date" kvs
  return PageData {SSG._title = t, SSG._author = a, SSG._date = d}

requireP :: Key -> [(Key, Value)] -> Parser Value
requireP k kvs =
  maybe
    (fail $ "Requires: " ++ unpack k ++ " in " ++ show kvs)
    return
    (lookup k kvs)

parseHeader :: Parser [(Key, Value)]
parseHeader = many kv
  where
    kv = string "//" >> liftM2 (,) key value
    key = (strip . pack <$> many1 (noneOf ":")) <* char ':'
    value = (strip . pack <$> many (noneOf "\n")) <* char '\n'

rest :: Parser Text
rest = pack <$> many anyToken
