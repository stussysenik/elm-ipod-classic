port module Export exposing
    ( requestSvgString
    , requestGifFrames
    , svgStringReceived
    )


{-| Ports for static SVG export and animated GIF batch export.

The JS shim receives these commands, renders frames, and triggers downloads.
-}


{-| Ask the JS shim to serialize the current SVG DOM to a string
and send it back through `svgStringReceived`.
-}
port requestSvgString : () -> Cmd msg


{-| Ask the JS shim to capture a sequence of frames for GIF encoding.
Payload: { startTime : Float, endTime : Float, fps : Int }
-}
port requestGifFrames : { startTime : Float, endTime : Float, fps : Int } -> Cmd msg


{-| Subscription from JS shim carrying the serialized SVG string.
-}
port svgStringReceived : (String -> msg) -> Sub msg
