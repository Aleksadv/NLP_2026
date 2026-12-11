import Data.List (sortOn, elemIndex)
import Data.Maybe (listToMaybe, mapMaybe, fromJust)
type Cell = (Int,Int)
moves :: [Cell] -> Cell -> [Cell]
moves path (r,c) = [(x,y) | a <- [-2,-1,1,2], b <- [-2,-1,1,2],
                     abs a + abs b == 3, let x=r+a, let y=c+b,
                     x>=0, x<5, y>=0, y<5, (x,y) `notElem` path]
tour :: [Cell] -> Maybe [Cell]
tour path | length path == 25 = Just (reverse path)
tour path = listToMaybe (mapMaybe (\q -> tour (q:path)) ordered)
  where ordered = sortOn (\q -> length (moves (q:path) q)) (moves path (head path))
main :: IO ()
main = case tour [(0,0)] of
  Nothing -> putStrLn "No tour"
  Just p -> mapM_ (\r -> print [1 + fromJust (elemIndex (r,c) p) | c <- [0..4]]) [0..4]
