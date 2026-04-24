module Loader exposing (view)

import Svg exposing (..)
import Svg.Attributes exposing (..)


{-| Apple-style 12-tick radial spinner.
The tick opposite the current time index is brightest.
-}
ticks : Int
ticks =
    12


radius : Float
radius =
    16


tickLen : Float
tickLen =
    8


tickWidth : Float
tickWidth =
    3


view : Float -> Svg msg
view t =
    let
        activeIndex =
            floor (t * 12) |> modBy ticks

        tickView i =
            let
                rotation =
                    toFloat i * (360 / toFloat ticks)

                distance =
                    Basics.min (modBy ticks (activeIndex - i)) (modBy ticks (i - activeIndex))

                alpha =
                    1.0 - (toFloat distance / toFloat (ticks // 2))
            in
            line
                [ x1 "0"
                , y1 (String.fromFloat -(radius + tickLen))
                , x2 "0"
                , y2 (String.fromFloat -radius)
                , stroke "white"
                , strokeWidth (String.fromFloat tickWidth)
                , strokeLinecap "round"
                , opacity (String.fromFloat (Basics.max 0.1 alpha))
                , transform ("rotate(" ++ String.fromFloat rotation ++ ")")
                ]
                []
    in
    g []
        (List.range 0 (ticks - 1) |> List.map tickView)
