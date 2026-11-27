import Data.List (nubBy)
import Data.Function (on)
import Data.Algorithm.Diff (getDiff)
{-
count box IDs which have 2/3 repeatinng letters in it
it can occur that one box ID has 2 and 3 same letters so it counts for both, but they have to be distinctive
multiply both findings togehter
-}

countLetter :: String -> Char -> Int
countLetter str c = length $ filter (== c) str

-- "abcdea" -> [("a", 2), ("b", 1), ("c", 1), ("d", 1)]
buildLetterMap :: String -> [(Char, Int)]
buildLetterMap (x : xs) = filter ((>1) . snd) $ (x, 1 + (countLetter xs x)) : buildLetterMap (filter (/= x) xs)
buildLetterMap [] = []

-- Find distinct (_,3) (_,2) tuples
findDistinctTuples :: [(Char, Int)] -> [(Char, Int)]
findDistinctTuples = nubBy ((==) `on` snd)

-- [(), ...] -> (twos, threes)
computeChecksum [] tup = tup
computeChecksum ((_, n):xs) (a, b) | n == 3 = computeChecksum xs (a,  b+1)
                                   | n == 2 = computeChecksum xs (a + 1,b)
                                   | otherwise = computeChecksum xs (a, b)

hammingDistance :: String -> String -> Int
hammingDistance str1 str2 = length (filter id (zipWith (/=) str1 str2)) 


commonChars :: String -> String -> String
commonChars a b = [x | (x, y) <- zip a b , x == y]

-- getBoxIDs :: [String] -> String
getBoxIDs xs = head $ take 1 [commonChars a b | a <- xs, b <- xs, hammingDistance a b == 1]

main = do
  input <- readFile "puzzles/02.in"
  let splitted = lines input
  -- print splitted
  let (a,b) = computeChecksum (concatMap (findDistinctTuples . buildLetterMap) splitted) (0,0)
  print (a * b) -- Part 1
  let p2 = getBoxIDs splitted
  print p2
  

