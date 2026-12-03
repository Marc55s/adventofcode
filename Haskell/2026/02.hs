import Data.List (elemIndex, tails, sortBy, maximumBy)
import Data.Ord (comparing)
import Data.Maybe (catMaybes, fromJust)
import Data.Data (Data)
import Data.Hashable (Hashable)
import qualified Data.Map.Strict as Map
import Data.ByteString (stripSuffix)

mapWithNext :: (a -> a -> b) -> [a] -> [Maybe b]
mapWithNext op xs = map g (tails xs)
  where
  g (x:y:_) = Just (op x y)
  g _       = Nothing

diffIndices :: Char -> Char -> Maybe Int
diffIndices a b = (-) <$> elemIndex b "roygbv" <*> elemIndex a "roygbv"

wrap :: Int -> Int -> Int
wrap n d = (d - 1) `mod` n + 1

testDiff :: Char -> Char -> Int
testDiff x y =  wrap 6 $ fromJust (diffIndices x y)

unpack :: Maybe (Maybe Int) -> Int
unpack (Just (Just x)) = x
unpack _               = 0

{--
build map with count of each waypoint
start with 'r'
    take next max_distance waypoint until empty
    calculate next_waypoint with largest diff
    repeat till empty
--}

sortCandidats current = sortBy (comparing (testDiff current))

getDistance wayPointOrder splitted = result
    where
        firstVal = (fmap . fmap) (wrap 6) (Just (elemIndex (head splitted) wayPointOrder))
        diffs = mapWithNext ((fmap . fmap . fmap) (wrap 6) diffIndices) splitted
        result = sum $ map unpack (firstVal : diffs) -- Part 1

main :: IO ()
main = do
  raw <- readFile "puzzles/02.in"
  let wayPointOrder = "roygbv"
      splitted      = filter (`elem` wayPointOrder) raw
  print $ getDistance wayPointOrder splitted
  print . getDistance wayPointOrder $ reverse $ sortCandidats 'r' splitted
