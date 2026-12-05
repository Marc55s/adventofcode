import Control.Monad (foldM)
import Data.Char (isLetter)
import Data.Map.Strict qualified as Map
import Data.Maybe (isJust)

extractLetters :: String -> [Char]
extractLetters = filter isLetter

step :: Map.Map Int Char -> (Int, Char) -> Maybe (Map.Map Int Char)
step boxes (_, '?') = Just boxes
step boxes (box, letter) = case Map.lookup box boxes of
  Nothing -> Just (Map.insert box letter boxes)
  Just letterFromMap -> if letterFromMap == letter then Just boxes else Nothing

tryConfigs :: String -> Int -> Bool
tryConfigs barcode n = isJust (foldM step Map.empty pairs) -- use foldM instead of foldr to break on non matching barcode-pattern
  where
    pairs = zip (cycle [0 .. (n - 1)]) barcode

countInstructions :: String -> Int
countInstructions barcode = go 1
  where
    go n =
      if tryConfigs barcode n
        then n
        else go (n + 1)

main = do
  formatted <- lines <$> readFile "puzzles/04.in"
  let barcodes = formatted
  let barcode = concat formatted
  print $ sum $ map countInstructions barcodes
  print $ countInstructions barcode
