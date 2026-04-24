module Stars exposing (view)

import Svg exposing (..)
import Svg.Attributes exposing (..)


starSize : String
starSize =
    "14"


starSpacing : Float
starSpacing =
    15


filledColor : String
filledColor =
    "#000000"


emptyColor : String
emptyColor =
    "#cccccc"


{-| Render a 5-star rating at the given origin.
Rating is clamped to 0-5.
-}
view : Int -> Float -> Float -> Svg msg
view rating x_ y_ =
    let
        clamped =
            clamp 0 5 rating

        starView idx =
            let
                starX =
                    x_ + toFloat idx * starSpacing

                color =
                    if idx < clamped then
                        filledColor

                    else
                        emptyColor
            in
            text_
                [ x (String.fromFloat starX)
                , y (String.fromFloat y_)
                , fontSize starSize
                , fill color
                , fontFamily "-apple-system, \"Helvetica Neue\", Helvetica, Arial, sans-serif"
                ]
                [ text "\u{2605}" ]
    in
    g []
        (List.range 0 4 |> List.map starView)
