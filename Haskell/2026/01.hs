import qualified Data.Map.Strict as Map
import Data.List (sortOn)
import Data.Ord (Down (..))

main = do
    splitted <- lines <$> readFile "puzzles/01.in"
    let ids = map read splitted
    let counts = Map.toList $ foldr (\a -> Map.insertWith (+) a 1) Map.empty ids
        mostCommon = map fst $ sortOn (Down . snd) counts
        leastCommon = map fst $ sortOn snd counts
    print . product $ take 3 mostCommon
    print . product $ take 3 leastCommon
