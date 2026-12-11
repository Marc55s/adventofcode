import Data.List.Split (splitOn)
import Debug.Trace

substring :: Int -> Int -> String -> String
substring start len = take len . drop start

slice :: Int -> Int -> String -> String
slice from to = take (to - from) . drop from

passBuilder :: [Char] -> Int -> Int -> Int -> String
passBuilder strseq passStart passLen step
  | step == 0 =
      -- trace ("Step: " ++ show step ++ " " ++ strseq ++ " + " ++ pieceStart) $
        passBuilder (strseq ++ pieceStart) passStart passLen (step + 1)
  | length strseq <= passStart + passLen =
      -- trace ("Step: " ++ show step ++ " " ++ strseq ++ " + " ++ piece) $
        passBuilder (strseq ++ piece) passStart passLen (step + 1)
  | otherwise = slice (passStart-1) (passLen + passStart -1) strseq
  where
    piece = reverse (slice step (step + step + 1) strseq)
    pieceStart = reverse (slice 0 1 strseq)

{--
Part two considerations:
get step block from position and backtrace only the needed position and resolve to letters from seed

step = f(position_index)

f :: Int -> Int
n * (n+1) / 2 = pos
n * (n+1) = 2*pos
n² + n = 2 * pos

n² + n - 2p =
n_1_2 =  -1 +- sqrt(1-4*(-2pos) ) / 2

--
f p = sqrt(2 * p + 0.25) - 0.5

--}

stepsFrom :: Int -> Int
stepsFrom p = floor $ sqrt (2 * fromIntegral p + 0.25) - 0.5

backtrace p seedLen
  | p > seedLen - 1 =  backtrace source seedLen
  | otherwise = p
    where step_num = stepsFrom (p-seedLen) + 1
          offset = p - seedLen - (step_num * (step_num - 1)) `div` 2
          source = 2 * step_num - 2 - offset

main :: IO ()
main = do
  formatted <- lines <$> readFile "puzzles/08.in"
  let splitted = map (splitOn ": ") formatted
  let seed     = head splitted !! 1
      passLen  = read ((splitted !! 2) !! 1)
      passStart  = read ((splitted !! 1) !! 1)
      p1_solution = passBuilder seed passStart passLen 0
      start_p2 = 10 ^ 14 + passStart
      pass2    = [ seed !! backtrace (i - 1) (length seed)
                 | i <- [start_p2 .. start_p2 + passLen - 1] ]
  print p1_solution
  print pass2
  pure ()
