import Data.List.Split (splitOn)
import qualified Data.Set as Set

intHelper :: String -> Int
intHelper ('+':digits) = read digits
intHelper ('-':digits) = negate $ read digits
intHelper _ = 0


firstRepeat :: Set.Set Int -> [Int] -> Int
firstRepeat seen (c:cs)
    | c `Set.member` seen = c
    | otherwise           = firstRepeat (Set.insert c seen) cs

main = do
    input <- readFile "puzzles/01.in"
    let splitted = lines input 
    let intlist = map intHelper splitted
    print (sum intlist)
    let twice = firstRepeat Set.empty $ scanl (+) 0 (cycle intlist)
    print twice
