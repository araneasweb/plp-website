{-# LANGUAGE OverloadedStrings #-}

import qualified Data.ByteString.Lazy as BS
import Data.Monoid (mappend)
import Hakyll
import Skylighting.Styles
import Text.Pandoc.Highlighting
import Text.Pandoc.Options (ReaderOptions (..), WriterOptions (..))

fromRight :: (Show a) => Either a b -> b
fromRight (Right x) = x
fromRight (Left s) = error $ show s

pandocCompilerWithStyle :: Style -> Compiler (Item String)
pandocCompilerWithStyle s =
    pandocCompilerWith
        defaultHakyllReaderOptions
        defaultHakyllWriterOptions
            { writerHighlightStyle = Just s
            }

siteCtx :: Context String
siteCtx =
    listField
        "pages"
        defaultContext
        (map (\i -> Item i "") <$> getMatches "pages/*")
        `mappend` defaultContext

postCtx :: Context String
postCtx =
    dateField "date" "%B %e, %Y"
        `mappend` siteCtx

main :: IO ()
main = do
    pandocCodeStyle <- fromRight <$> parseTheme <$> BS.readFile "./latte.theme"
    print pandocCodeStyle
    hakyll $ do
        match "images/*" $ do
            route idRoute
            compile copyFileCompiler

        create ["css/syntax.css"] $ do
            route idRoute
            compile $ do
                makeItem $ styleToCss pandocCodeStyle

        match "css/*" $ do
            route idRoute
            compile compressCssCompiler

        match "pages/*" $ do
            route $
                gsubRoute
                    "pages/"
                    (const "")
                    `composeRoutes` setExtension "html"
            compile $
                pandocCompilerWithStyle pandocCodeStyle
                    >>= loadAndApplyTemplate "templates/default.html" siteCtx
                    >>= relativizeUrls

        match "posts/*" $ do
            route $ setExtension "html"
            compile $
                pandocCompilerWithStyle pandocCodeStyle
                    >>= loadAndApplyTemplate "templates/post.html" postCtx
                    >>= loadAndApplyTemplate "templates/default.html" postCtx
                    >>= relativizeUrls

        create ["archive.html"] $ do
            route idRoute
            compile $ do
                posts <- recentFirst =<< loadAll "posts/*"
                let archiveCtx =
                        listField "posts" postCtx (return posts)
                            `mappend` constField "title" "Archives"
                            `mappend` siteCtx

                makeItem ""
                    >>= loadAndApplyTemplate "templates/archive.html" archiveCtx
                    >>= loadAndApplyTemplate "templates/default.html" archiveCtx
                    >>= relativizeUrls

        match "index.md" $ do
            route $ setExtension "html"
            compile $ do
                posts <- recentFirst =<< loadAll "posts/*"
                let indexCtx =
                        listField "posts" postCtx (return posts)
                            `mappend` siteCtx

                getResourceBody
                    >>= applyAsTemplate indexCtx
                    >>= renderPandoc
                    >>= loadAndApplyTemplate "templates/default.html" indexCtx
                    >>= relativizeUrls

        match "templates/*" $ compile templateBodyCompiler
