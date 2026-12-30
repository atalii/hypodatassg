module Web.Hypodata.SSG where

import CMark (Node)
import Data.Text (Text)

type Body = Node

type Footer = Maybe Node

data PageData = PageData {_title :: Text, _author :: Text, _date :: Maybe Text}

type Index = (PageData, Footer, Body)

type Page = (PageData, Body)

data Site = Site {_idx :: Maybe Index, _pages :: [Page]}
