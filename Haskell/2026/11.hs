import Data.List.Split (splitOn)
import Data.List (foldl', nub, sort)
import Debug.Trace
import Control.Monad (foldM)
import qualified Data.Set as Set

runAsm :: Int -> [String]-> Int
runAsm start instr
  | length instr > 3 = if start `cond_operation` cond_val then start `apply` value else start
  | otherwise = start `apply` value
    where val_operation = if instr !! 1 == "+" then (+) else (-)
          value = if first_elem == "acc" then read (instr !! 2) else read first_elem
          cond_operation = if instr !! 5 == "<" then (<) else (>)
          apply = if first_elem == "acc" then val_operation else flip val_operation
          cond_val = read (instr !! 6)
          first_elem = head instr

{--
Part 2 go in reverse and split at if paths than sort and take 40 elements

The paths got many numbers so compact them into ranges to be more efficient
--}

type Range = (Int, Int)

beforeR :: [String] -> Range -> [Range]
beforeR instr r
  | length instr > 3 = taken ++ skipped
  | otherwise        = [undoR r]
  where
    first_elem = head instr
    isPlus     = instr !! 1 == "+"
    value      = (if first_elem == "acc" then read (instr !! 2) else read first_elem) :: Int

    undoR (a, b)
      | first_elem == "acc" = if isPlus then (a - value, b - value) else (a + value, b + value)
      | isPlus              = (a - value, b - value)
      | otherwise           = (value - b, value - a)

    isLess = instr !! 5 == "<"
    c      = read (instr !! 6) :: Int

    (okLo, okHi) | isLess    = (minBound, c - 1)
                 | otherwise = (c + 1, maxBound)
    (noLo, noHi) | isLess    = (c, maxBound)
                 | otherwise = (minBound, c)

    clip (a, b) (x, y) = [(max a x, min b y) | max a x <= min b y]

    taken   = clip (undoR r) (okLo, okHi)
    skipped = clip r (noLo, noHi)

mergeR :: [Range] -> [Range]
mergeR = go . sort
  where
    go ((a, b) : (c, d) : rest)
      | c <= b + 1 = go ((a, max b d) : rest)
      | otherwise  = (a, b) : go ((c, d) : rest)
    go xs = xs

stepR :: [Range] -> [String] -> [Range]
stepR rs instr = mergeR (concatMap (beforeR instr) rs)


main :: IO ()
main = do
  formatted <- lines <$> readFile "puzzles/11.in"
  let northPolePi = 2026
  let input = map (drop 2 . splitOn " ") formatted :: [[String]]
  print $ foldl' runAsm 2026 input
  let final = foldl' stepR [(northPolePi, northPolePi)] (reverse input)
  print $ sum [hi - lo + 1 | (lo, hi) <- final]
  pure ()
