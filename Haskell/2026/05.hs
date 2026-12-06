import Data.List.Split
import qualified Data.Set as Set
import Control.Monad (replicateM, foldM)
import Data.Char (digitToInt)
import Data.List (isInfixOf, nub)
import Data.Maybe (mapMaybe)
import Data.Containers.ListUtils (nubOrd)
import Debug.Trace

toOct :: Int -> Int
toOct 0 = 0
toOct n = toOct (n `quot` 8) * 10 + n `rem` 8

replaceNums :: String -> Int -> Int
replaceNums [from, '-', '>', to] n = read (map swap (show n))
  where
    swap c = if c == from then to else c
replaceNums button _ = error ("bad button: " ++ button)

getOp :: String -> (Int -> Int)
getOp button
  | "->" `isInfixOf` button  = replaceNums button
  | button == "oct" = toOct
  | head button == '*' = (*) (read (tail button))
  | head button == '/' = (`div` read (tail button))
  | button == "bksp" = (`div` 10)
  | otherwise = \n -> read (show n ++ button)


firstLast::[a]->[a]
firstLast [] = []
firstLast [x] = []
firstLast xs = tail (init xs)

calculateNum :: [String] -> Int
calculateNum = foldl (flip getOp) 0

pressAll :: [String] -> Set.Set Int -> Set.Set Int
pressAll buttons values =
  Set.fromList [ press n b | n <- Set.toList values, b <- buttons ]
  where
    press n b
      | r >= 10000 = n -- Display limit
      | otherwise  = r
      where r = getOp b n

reachable :: [String] -> Set.Set Int
reachable buttons = go (Set.singleton 0) (Set.singleton 0)
  where
    go seen frontier
      | Set.null new = seen
      | otherwise    = go (Set.union seen new) new
      where
        new = pressAll buttons frontier Set.\\ seen

main = do
  formatted <- readFile "puzzles/05.in"
  let buttons = map (firstLast . filter (/= '\n')) (splitOn " " formatted)
  print $ sum . nub $ map calculateNum (replicateM 3 buttons) 
  let results = reachable buttons
  print (Set.size results, sum results)
