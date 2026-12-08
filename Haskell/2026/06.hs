import Data.List.Split
import Data.Array (assocs, (!))
import qualified Data.Graph.Inductive as G
import Data.List (minimumBy, nub, partition)
import Data.Ord

type Coord  = (Int, Int)
type NodeId = Int

toFgl :: [(Int, Int)] -> G.Gr () ()
toFgl es = G.undir (G.mkUGraph (nub (concat [[a, b] | (a, b) <- es])) es)

toPair :: String -> (Int, Int)
toPair s = let [a,b] = take 2 (splitOn "-" s) in (read a :: Int, read b :: Int)

buildEdges :: [String] -> [(Int, Int)]
buildEdges conns
  | length conns == 1 = [toPair (concat conns)]
  | otherwise = firstPair : map (\n -> (fst firstPair, read n :: Int)) (tail conns)
  where firstPair = toPair (head conns)

loadEdges :: IO [(Int, Int)]
loadEdges = do
  formatted <- lines <$> readFile "puzzles/06.in"
  return (concatMap (buildEdges . splitOn ",") formatted)

twoNeighbours :: G.Gr () () -> [Int]
twoNeighbours g = [n | n <- G.nodes g, length (G.suc g n) == 2]

shortestPath :: G.Gr () () -> Int -> Int -> Int
shortestPath g n1 n2 = length (G.esp n1 n2 g) - 1

totals :: G.Gr () () -> [(Int, Int)]
totals g = [(n, sum (map snd (G.level n g))) | n <- G.nodes g]

center :: G.Gr () () -> (Int, Int)
center = minimumBy (comparing snd) . totals

mdist :: Coord -> Coord -> Int
mdist (x1, y1) (x2, y2) = abs (x1 - x2) + abs (y1 - y2)

initialAnchors :: [(NodeId, Coord)]
initialAnchors =
  [ (1, (47, 30))
  , (2, (29, 59))
  , (3, (56, 35))
  ]

-- All integer coordinates at exact Manhattan distance d from (x0, y0)
diamondAt :: Int -> Coord -> [Coord]
diamondAt 0 p = [p]
diamondAt d (x0, y0) = nub $ concat
  [ [ (x0 + dx, y0 + remY)
    , (x0 + dx, y0 - remY)
    ]
  | dx <- [-d .. d]
  , let remY = d - abs dx
  ]

locate :: G.Gr () () -> Int -> Int -> [(NodeId, Coord)] -> NodeId -> [Coord]
locate _ _ _ [] _ = []
locate g maxX maxY ((a1Id, a1Pos) : restAnchors) targetId =
  let d1 = shortestPath g a1Id targetId
      otherDists = [ (pos, shortestPath g aid targetId) | (aid, pos) <- restAnchors ]
      inBounds (x, y) = x >= 0 && x <= maxX && y >= 0 && y <= maxY
  in [ c
     | c <- diamondAt d1 a1Pos
     , inBounds c
     , all (\(pos, dist) -> mdist c pos == dist) otherDists
     ]

resolveAll :: G.Gr () () -> Int -> Int -> [(NodeId, Coord)] -> [NodeId] -> ([(NodeId, Coord)], [(NodeId, [Coord])])
resolveAll g maxX maxY = go
  where
    go anchors [] = (anchors, [])
    go anchors pending =
      let evaluated = [ (nid, locate g maxX maxY anchors nid) | nid <- pending ]
          (unique, ambiguous) = partition (\(_, cs) -> length cs == 1) evaluated
          newAnchors = [ (nid, c) | (nid, [c]) <- unique ]
      in if null newAnchors
           then (anchors, ambiguous)
           else go (anchors ++ newAnchors) (map fst ambiguous)

anchorsWith4 :: [(NodeId, Coord)]
anchorsWith4 = initialAnchors ++ [(4, (34, 28))]

main :: IO ()
main = do
  edges <- loadEdges
  let g = toFgl edges
      corners = twoNeighbours g
      sampleTargets = take 20 (filter (`notElem` map fst initialAnchors) (G.nodes g))
      (resolved, ambiguous) = resolveAll g 100 100 initialAnchors sampleTargets
  print $ center g
  print ("2026 candidates", locate g 200 200 anchorsWith4 2026)
