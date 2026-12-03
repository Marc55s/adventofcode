import Data.List (nub)
import Data.Map.Strict qualified as Map

type Point = (Int, Int)
type World = Map.Map Point Char
type Square = (Point, Point, Point, Point)

toWorld :: [String] -> World
toWorld grid = Map.fromList [((r, c), x) | (r, row) <- zip [0 ..] grid, (c, x) <- zip [0 ..] row]

toInt :: Bool -> Int
toInt True = 1
toInt False = 0

isTree :: World -> Point -> Bool
isTree trees point = Map.lookup point trees == Just '#'

isSquare :: World -> Square -> Bool
isSquare m (a, b, c, d) = all (isTree m) (nub [a, b, c, d])

moveLeft (a, b) = (a - 1, b)
moveRight (a, b) = (a + 1, b)
moveUp (a, b) = (a, b - 1)
moveDown (a, b) = (a, b + 1)

rotateSquare :: Square -> Square
rotateSquare (a, b, c, d) = (moveRight a, moveDown b, moveLeft c, moveUp d)

-- Rotate until a.y == c.y
getAllRotations :: Square -> Int -> [Square]
getAllRotations _ 0 = []
getAllRotations sqr n = next : getAllRotations next (n - 1)
  where
    next = rotateSquare sqr

countSquaresRotate :: World -> Int -> Int
countSquaresRotate m l =
  length
    [ ()
      | x <- [0 .. l],
        y <- [0 .. l],
        s <- [1 .. l],
        x + s <= l && y + s <= l,
        let alignedSqrs = ((x, y), (x + s, y), (x + s, y + s), (x, y + s)) :: Square,
        let rotatedSqrs = getAllRotations alignedSqrs (s - 1),
        sqrsToCheck <- alignedSqrs : rotatedSqrs,
        isSquare m sqrsToCheck
    ]

countSquares :: World -> Int -> Int
countSquares m l =
  length
    [ ()
      | x <- [0 .. l],
        y <- [0 .. l],
        s <- [1 .. l],
        x + s <= l && y + s <= l,
        let alignedSqrs = ((x, y), (x + s, y), (x + s, y + s), (x, y + s)) :: Square,
        isSquare m alignedSqrs
    ]

main :: IO ()
main = do
  formatted <- lines <$> readFile "puzzles/03.in"
  let grid = toWorld formatted
  print $ countSquares grid (length formatted)
  print $ countSquaresRotate grid (length formatted)
