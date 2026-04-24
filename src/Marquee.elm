module Marquee exposing (offset)


{-| Pure function: given elapsed time, rendered text width, and clip width,
compute the horizontal scroll offset for a pause-scroll-pause marquee.

Pattern: pause 1s → scroll right at 40px/s → pause 1s → snap back → repeat
-}
speed : Float
speed =
    40.0


pauseDuration : Float
pauseDuration =
    1.0


offset : Float -> Float -> Float -> Float
offset t textWidth clipWidth =
    let
        scrollDistance =
            Basics.max 0 (textWidth - clipWidth + 10)

        scrollTime =
            if scrollDistance <= 0 then
                0

            else
                scrollDistance / speed

        cycleTime =
            2 * pauseDuration + scrollTime

        cyclePos =
            if cycleTime <= 0 then
                0

            else
                t - toFloat (floor (t / cycleTime)) * cycleTime
    in
    if cyclePos < pauseDuration then
        0

    else if cyclePos < pauseDuration + scrollTime then
        speed * (cyclePos - pauseDuration)

    else
        scrollDistance
