module View exposing (view)

import Html exposing (Html)
import Loader
import Marquee
import Model exposing (Model)
import Stars
import Svg exposing (..)
import Svg.Attributes exposing (..)


-- Dimensions based on image 4 reference proportions

shellW : Float
shellW =
    370


shellH : Float
shellH =
    620


shellRx : Float
shellRx =
    36


shellInnerRx : Float
shellInnerRx =
    33


screenFrameW : Float
screenFrameW =
    310


screenFrameH : Float
screenFrameH =
    234


screenOuterRx : Float
screenOuterRx =
    6


screenInnerRx : Float
screenInnerRx =
    4


statusBarH : Float
statusBarH =
    18


lcdX : Float
lcdX =
    30


lcdY : Float
lcdY =
    24


lcdW : Float
lcdW =
    310


lcdH : Float
lcdH =
    234


wheelSize : Float
wheelSize =
    220


wheelCx : Float
wheelCx =
    210


wheelCy : Float
wheelCy =
    470


centerBtnSize : Float
centerBtnSize =
    84


view : Model -> Html msg
view model =
    svg
        [ viewBox "0 0 420 720"
        , width "100%"
        , height "100%"
        , preserveAspectRatio "xMidYMid meet"
        ]
        [ viewDefs
        , viewBodyShadow
        , viewBody
        , viewScreenSurround model
        , viewClickWheel model
        ]


viewDefs : Svg msg
viewDefs =
    Svg.defs []
        [ -- Body surface: multi-layer metallic sheen
          linearGradient
            [ id "bodySheen"
            , x1 "0"
            , y1 "0"
            , x2 "1"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.22)" ] []
            , stop [ offset "18%", stopColor "rgba(255,255,255,0.07)" ] []
            , stop [ offset "34%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , linearGradient
            [ id "bodyVignette"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.04)" ] []
            , stop [ offset "40%", stopColor "rgba(255,255,255,0)" ] []
            , stop [ offset "100%", stopColor "rgba(0,0,0,0.08)" ] []
            ]
        , radialGradient
            [ id "bodyBottomShadow"
            , cx "50%"
            , cy "102%"
            , r "44%"
            ]
            [ stop [ offset "0%", stopColor "rgba(0,0,0,0.14)" ] []
            , stop [ offset "100%", stopColor "rgba(0,0,0,0)" ] []
            ]
        , linearGradient
            [ id "bodyTopHighlight"
            , x1 "0"
            , y1 "0"
            , x2 "1"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.32)" ] []
            , stop [ offset "18%", stopColor "rgba(255,255,255,0.10)" ] []
            , stop [ offset "54%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , linearGradient
            [ id "bodyBottomFade"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0)" ] []
            , stop [ offset "74%", stopColor "rgba(0,0,0,0.06)" ] []
            , stop [ offset "100%", stopColor "rgba(0,0,0,0.10)" ] []
            ]
        , -- Screen surround gradient
          linearGradient
            [ id "screenSurround"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#8A8A8A" ] []
            , stop [ offset "16%", stopColor "#707070" ] []
            , stop [ offset "100%", stopColor "#555555" ] []
            ]
        , linearGradient
            [ id "screenInnerShadow"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.04)" ] []
            , stop [ offset "18%", stopColor "rgba(255,255,255,0)" ] []
            , stop [ offset "100%", stopColor "rgba(0,0,0,0.06)" ] []
            ]
        , -- Glass overlay on screen
          linearGradient
            [ id "glassOverlay"
            , x1 "0"
            , y1 "0"
            , x2 "1"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.08)" ] []
            , stop [ offset "18%", stopColor "rgba(255,255,255,0.022)" ] []
            , stop [ offset "40%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , linearGradient
            [ id "glassOverlayBottom"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.01)" ] []
            , stop [ offset "30%", stopColor "rgba(255,255,255,0)" ] []
            , stop [ offset "100%", stopColor "rgba(0,0,0,0.035)" ] []
            ]
        , -- Status bar
          linearGradient
            [ id "statusBarGradient"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#E8E8E8" ] []
            , stop [ offset "100%", stopColor "#B8B8B8" ] []
            ]
        , -- Progress bar
          linearGradient
            [ id "progressGradient"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#68B5F2" ] []
            , stop [ offset "100%", stopColor "#3189D3" ] []
            ]
        , linearGradient
            [ id "progressGloss"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.45)" ] []
            , stop [ offset "100%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , -- Artwork reflection
          linearGradient
            [ id "artReflection"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "rgba(221,221,221,0.30)" ] []
            , stop [ offset "100%", stopColor "rgba(221,221,221,0)" ] []
            ]
        , -- Wheel gradients
          linearGradient
            [ id "wheelGradient"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#FAFAF5" ] []
            , stop [ offset "50%", stopColor "#F2F2EC" ] []
            , stop [ offset "100%", stopColor "#E8E8E3" ] []
            ]
        , linearGradient
            [ id "wheelCenterGradient"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#F5F5F5" ] []
            , stop [ offset "50%", stopColor "#E8E8E8" ] []
            , stop [ offset "100%", stopColor "#D8D8D8" ] []
            ]
        , radialGradient
            [ id "wheelHighlight"
            , cx "38%"
            , cy "26%"
            , r "58%"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.32)" ] []
            , stop [ offset "36%", stopColor "rgba(255,255,255,0.06)" ] []
            , stop [ offset "58%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , radialGradient
            [ id "centerBtnHighlight"
            , cx "50%"
            , cy "34%"
            , r "70%"
            ]
            [ stop [ offset "0%", stopColor "rgba(255,255,255,0.50)" ] []
            , stop [ offset "44%", stopColor "rgba(255,255,255,0.12)" ] []
            , stop [ offset "72%", stopColor "rgba(255,255,255,0)" ] []
            ]
        , -- Battery fill
          linearGradient
            [ id "batteryFill"
            , x1 "0"
            , y1 "0"
            , x2 "0"
            , y2 "1"
            ]
            [ stop [ offset "0%", stopColor "#AAE06D" ] []
            , stop [ offset "100%", stopColor "#77B740" ] []
            ]
        , Svg.clipPath [ id "screenContentClip" ]
            [ rect
                [ x "31"
                , y "25"
                , width "308"
                , height "232"
                , rx "4"
                ]
                []
            ]
        ]


viewBodyShadow : Svg msg
viewBodyShadow =
    let
        shellX =
            (420 - shellW) / 2

        shellY =
            20
    in
    g []
        [ -- Main drop shadow
          rect
            [ x (String.fromFloat (shellX + 4))
            , y (String.fromFloat (shellY + 12))
            , width (String.fromFloat shellW)
            , height (String.fromFloat shellH)
            , rx (String.fromFloat shellRx)
            , fill "rgba(0,0,0,0.18)"
            , Svg.Attributes.filter "blur(14px)"
            ]
            []
        , -- Secondary soft shadow
          rect
            [ x (String.fromFloat (shellX - 2))
            , y (String.fromFloat (shellY + 8))
            , width (String.fromFloat (shellW + 4))
            , height (String.fromFloat (shellH + 4))
            , rx (String.fromFloat shellRx)
            , fill "rgba(0,0,0,0.08)"
            , Svg.Attributes.filter "blur(8px)"
            ]
            []
        ]


viewBody : Svg msg
viewBody =
    let
        shellX =
            (420 - shellW) / 2

        shellY =
            20
    in
    g []
        [ -- Base body
          rect
            [ x (String.fromFloat shellX)
            , y (String.fromFloat shellY)
            , width (String.fromFloat shellW)
            , height (String.fromFloat shellH)
            , rx (String.fromFloat shellRx)
            , fill "#D8D8D8"
            , stroke "rgba(96,102,110,0.24)"
            , strokeWidth "1"
            ]
            []
        , -- Diagonal sheen
          rect
            [ x (String.fromFloat shellX)
            , y (String.fromFloat shellY)
            , width (String.fromFloat shellW)
            , height (String.fromFloat shellH)
            , rx (String.fromFloat shellRx)
            , fill "url(#bodySheen)"
            ]
            []
        , -- Vertical vignette
          rect
            [ x (String.fromFloat shellX)
            , y (String.fromFloat shellY)
            , width (String.fromFloat shellW)
            , height (String.fromFloat shellH)
            , rx (String.fromFloat shellRx)
            , fill "url(#bodyVignette)"
            ]
            []
        , -- Bottom radial shadow
          rect
            [ x (String.fromFloat shellX)
            , y (String.fromFloat shellY)
            , width (String.fromFloat shellW)
            , height (String.fromFloat shellH)
            , rx (String.fromFloat shellRx)
            , fill "url(#bodyBottomShadow)"
            ]
            []
        , -- Top-left highlight arc
          rect
            [ x (String.fromFloat (shellX + 8))
            , y (String.fromFloat (shellY + 4))
            , width (String.fromFloat (shellW * 0.76))
            , height (String.fromFloat (shellH * 0.34))
            , rx "88"
            , fill "url(#bodyTopHighlight)"
            , opacity "0.55"
            ]
            []
        , -- Bottom fade
          rect
            [ x (String.fromFloat shellX)
            , y (String.fromFloat (shellY + shellH * 0.65))
            , width (String.fromFloat shellW)
            , height (String.fromFloat (shellH * 0.35))
            , rx (String.fromFloat shellRx)
            , fill "url(#bodyBottomFade)"
            ]
            []
        , -- Inner rim light
          rect
            [ x (String.fromFloat (shellX + 3))
            , y (String.fromFloat (shellY + 3))
            , width (String.fromFloat (shellW - 6))
            , height (String.fromFloat (shellH - 6))
            , rx (String.fromFloat shellInnerRx)
            , fill "none"
            , stroke "rgba(255,255,255,0.14)"
            , strokeWidth "1"
            ]
            []
        ]


viewScreenSurround : Model -> Svg msg
viewScreenSurround model =
    let
        frameX =
            lcdX

        frameY =
            lcdY
    in
    g []
        [ -- Outer surround
          rect
            [ x (String.fromFloat frameX)
            , y (String.fromFloat frameY)
            , width (String.fromFloat screenFrameW)
            , height (String.fromFloat screenFrameH)
            , rx (String.fromFloat screenOuterRx)
            , fill "url(#screenSurround)"
            , stroke "rgba(60,60,60,0.10)"
            , strokeWidth "1"
            ]
            []
        , -- Inner shadow overlay
          rect
            [ x (String.fromFloat (frameX + 1))
            , y (String.fromFloat (frameY + 1))
            , width (String.fromFloat (screenFrameW - 2))
            , height (String.fromFloat (screenFrameH - 2))
            , rx (String.fromFloat (screenOuterRx - 1))
            , fill "url(#screenInnerShadow)"
            ]
            []
        , -- Screen content area
          viewScreen model
        , -- Glass overlay (top-left sheen)
          rect
            [ x (String.fromFloat (frameX + 1))
            , y (String.fromFloat (frameY + 1))
            , width (String.fromFloat (screenFrameW - 2))
            , height (String.fromFloat (screenFrameH - 2))
            , rx (String.fromFloat (screenOuterRx - 1))
            , fill "url(#glassOverlay)"
            , pointerEvents "none"
            ]
            []
        , -- Glass overlay (bottom shadow)
          rect
            [ x (String.fromFloat (frameX + 1))
            , y (String.fromFloat (frameY + 1))
            , width (String.fromFloat (screenFrameW - 2))
            , height (String.fromFloat (screenFrameH - 2))
            , rx (String.fromFloat (screenOuterRx - 1))
            , fill "url(#glassOverlayBottom)"
            , pointerEvents "none"
            ]
            []
        , -- Top-left strong highlight
          rect
            [ x (String.fromFloat (frameX + 11))
            , y (String.fromFloat (frameY + 9))
            , width "148"
            , height "75"
            , rx "18"
            , fill "url(#bodyTopHighlight)"
            , opacity "0.25"
            , pointerEvents "none"
            ]
            []
        ]


viewScreen : Model -> Svg msg
viewScreen model =
    let
        contentX =
            lcdX + 1

        contentY =
            lcdY + 1

        contentW =
            screenFrameW - 2

        contentH =
            screenFrameH - 2
    in
    g [ Svg.Attributes.clipPath "url(#screenContentClip)" ]
        [ rect
            [ x (String.fromFloat contentX)
            , y (String.fromFloat contentY)
            , width (String.fromFloat contentW)
            , height (String.fromFloat contentH)
            , rx (String.fromFloat screenInnerRx)
            , fill "#F7F7F5"
            , stroke "#9B9B9B"
            , strokeWidth "1"
            ]
            []
        , viewStatusBar model
        , if model.showLoader then
            viewLoader model

          else
            viewNowPlaying model
        ]


viewStatusBar : Model -> Svg msg
viewStatusBar model =
    let
        barX =
            lcdX + 1

        barY =
            lcdY + 1

        barW =
            screenFrameW - 2
    in
    g []
        [ rect
            [ x (String.fromFloat barX)
            , y (String.fromFloat barY)
            , width (String.fromFloat barW)
            , height (String.fromFloat statusBarH)
            , rx "3"
            , fill "url(#statusBarGradient)"
            ]
            []
        , line
            [ x1 (String.fromFloat barX)
            , y1 (String.fromFloat (barY + statusBarH))
            , x2 (String.fromFloat (barX + barW))
            , y2 (String.fromFloat (barY + statusBarH))
            , stroke "#9B9B9B"
            , strokeWidth "1"
            ]
            []
        , -- Play indicator (blue triangle)
          if model.isPlaying then
            polygon
                [ points (playIconPoints (barX + 6) (barY + 5) 6)
                , fill "#3B79C4"
                ]
                []

          else
            g []
                [ rect [ x (String.fromFloat (barX + 5)), y (String.fromFloat (barY + 4)), width "1.5", height "10", rx "0.5", fill "#3B79C4" ] []
                , rect [ x (String.fromFloat (barX + 8)), y (String.fromFloat (barY + 4)), width "1.5", height "10", rx "0.5", fill "#3B79C4" ] []
                ]
        , -- "Now Playing" text
          text_
            [ x (String.fromFloat (barX + 15))
            , y (String.fromFloat (barY + 13))
            , fontSize "9.5"
            , fontWeight "600"
            , fill "#4A4A4A"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.01em"
            ]
            [ text "Now Playing" ]
        , -- Battery
          viewBattery (barX + barW - 22) (barY + 4)
        ]


viewBattery : Float -> Float -> Svg msg
viewBattery x_ y_ =
    g []
        [ rect
            [ x (String.fromFloat x_)
            , y (String.fromFloat y_)
            , width "15"
            , height "7"
            , rx "1"
            , fill "#F7F7F5"
            , stroke "#7B7B7B"
            , strokeWidth "0.8"
            ]
            []
        , rect
            [ x (String.fromFloat (x_ + 1.5))
            , y (String.fromFloat (y_ + 1.5))
            , width "8"
            , height "4"
            , rx "0.5"
            , fill "url(#batteryFill)"
            ]
            []
        , rect
            [ x (String.fromFloat (x_ + 15))
            , y (String.fromFloat (y_ + 2.5))
            , width "1.5"
            , height "2"
            , rx "0.3"
            , fill "#7B7B7B"
            ]
            []
        ]


viewLoader : Model -> Svg msg
viewLoader model =
    g
        [ transform ("translate(" ++ String.fromFloat (lcdX + screenFrameW / 2) ++ "," ++ String.fromFloat (lcdY + screenFrameH / 2) ++ ")")
        ]
        [ Loader.view model.currentTime
        ]


viewNowPlaying : Model -> Svg msg
viewNowPlaying model =
    let
        contentTop =
            lcdY + statusBarH + 1

        artSize =
            96

        artX =
            lcdX + 8

        artY =
            contentTop + 10

        metaX =
            artX + artSize + 8

        titleY =
            artY + 12

        artistY =
            titleY + 16

        albumY =
            artistY + 15

        starsY =
            albumY + 15

        trackCountY =
            starsY + 16

        progressY =
            lcdY + screenFrameH - 32

        progressX =
            lcdX + 12

        progressW =
            screenFrameW - 24

        progressH =
            5

        timeY =
            progressY + progressH + 4

        titleText =
            model.track.title

        titleWidth =
            toFloat (String.length titleText) * 7.5

        marqueeOffset =
            if model.marqueeEnabled && titleWidth > 190 then
                Marquee.offset model.currentTime titleWidth 190

            else
                0
    in
    g []
        [ -- Album art
          rect
            [ x (String.fromFloat artX)
            , y (String.fromFloat artY)
            , width (String.fromFloat artSize)
            , height (String.fromFloat artSize)
            , fill "#F0F0EE"
            , stroke "#B8B8B8"
            , strokeWidth "1"
            ]
            []
        , -- Note icon
          text_
            [ x (String.fromFloat (artX + artSize / 2))
            , y (String.fromFloat (artY + artSize / 2 + 4))
            , textAnchor "middle"
            , fontSize "24"
            , fill "#CCCCCC"
            ]
            [ text "♪" ]
        , -- Art shadow
          rect
            [ x (String.fromFloat (artX + 1))
            , y (String.fromFloat (artY + artSize))
            , width (String.fromFloat (artSize - 2))
            , height "28"
            , fill "url(#artReflection)"
            ]
            []
        , -- Title (screenContentClip keeps it inside the LCD)
          text_
            [ x (String.fromFloat (metaX - marqueeOffset))
            , y (String.fromFloat titleY)
            , fontSize "13"
            , fontWeight "600"
            , fill "#111111"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.02em"
            ]
            [ text titleText
            ]
        , -- Artist
          text_
            [ x (String.fromFloat metaX)
            , y (String.fromFloat artistY)
            , fontSize "10.5"
            , fontWeight "500"
            , fill "#333333"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.01em"
            ]
            [ text model.track.artist ]
        , -- Album
          text_
            [ x (String.fromFloat metaX)
            , y (String.fromFloat albumY)
            , fontSize "10"
            , fontWeight "500"
            , fill "#555555"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.01em"
            ]
            [ text model.track.album ]
        , -- Star rating
          Stars.view model.rating metaX starsY
        , -- Track count
          text_
            [ x (String.fromFloat metaX)
            , y (String.fromFloat trackCountY)
            , fontSize "9.5"
            , fontWeight "500"
            , fill "#444444"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "0.01em"
            ]
            [ text (String.fromInt model.trackNumber ++ " of " ++ String.fromInt model.totalTracks) ]
        , -- Progress bar background
          rect
            [ x (String.fromFloat progressX)
            , y (String.fromFloat progressY)
            , width (String.fromFloat progressW)
            , height (String.fromFloat progressH)
            , rx "2.5"
            , fill "#F0F0F0"
            , stroke "#BBBBBB"
            , strokeWidth "0.8"
            ]
            []
        , -- Progress fill
          rect
            [ x (String.fromFloat progressX)
            , y (String.fromFloat progressY)
            , width (String.fromFloat (progressW * model.playbackProgress))
            , height (String.fromFloat progressH)
            , rx "2.5"
            , fill "url(#progressGradient)"
            ]
            []
        , -- Progress gloss
          rect
            [ x (String.fromFloat progressX)
            , y (String.fromFloat progressY)
            , width (String.fromFloat progressW)
            , height "3"
            , rx "1.5"
            , fill "url(#progressGloss)"
            , pointerEvents "none"
            ]
            []
        , -- Elapsed time
          text_
            [ x (String.fromFloat progressX)
            , y (String.fromFloat timeY)
            , fontSize "9.5"
            , fontWeight "600"
            , fill "#000000"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.02em"
            , fontVariant "tabular-nums"
            ]
            [ text (formatTime (model.playbackProgress * model.track.duration)) ]
        , -- Remaining time
          text_
            [ x (String.fromFloat (progressX + progressW))
            , y (String.fromFloat timeY)
            , textAnchor "end"
            , fontSize "9.5"
            , fontWeight "600"
            , fill "#000000"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "-0.02em"
            , fontVariant "tabular-nums"
            ]
            [ text ("-" ++ formatTime ((1 - model.playbackProgress) * model.track.duration)) ]
        ]


formatTime : Float -> String
formatTime seconds =
    let
        m =
            floor seconds // 60

        s =
            modBy 60 (floor seconds)
    in
    String.fromInt m ++ ":" ++ (if s < 10 then "0" else "") ++ String.fromInt s


viewClickWheel : Model -> Svg msg
viewClickWheel model =
    let
        wheelR =
            wheelSize / 2

        centerR =
            centerBtnSize / 2
    in
    g []
        [ -- Wheel shadow (outer glow)
          circle
            [ cx (String.fromFloat wheelCx)
            , cy (String.fromFloat wheelCy)
            , r (String.fromFloat (wheelR + 4))
            , fill "rgba(0,0,0,0.06)"
            , Svg.Attributes.filter "blur(6px)"
            ]
            []
        , -- Wheel surface
          circle
            [ cx (String.fromFloat wheelCx)
            , cy (String.fromFloat wheelCy)
            , r (String.fromFloat wheelR)
            , fill "url(#wheelGradient)"
            , stroke "#C8C8C8"
            , strokeWidth "1"
            ]
            []
        , -- Wheel radial highlight
          circle
            [ cx (String.fromFloat wheelCx)
            , cy (String.fromFloat wheelCy)
            , r (String.fromFloat (wheelR - 2))
            , fill "url(#wheelHighlight)"
            , pointerEvents "none"
            ]
            []
        , -- MENU label
          text_
            [ x (String.fromFloat wheelCx)
            , y (String.fromFloat (wheelCy - wheelR + 22))
            , textAnchor "middle"
            , fontSize "10"
            , fontWeight "700"
            , fill "#999999"
            , fontFamily "\"Helvetica Neue\", Helvetica, Arial, sans-serif"
            , letterSpacing "0.06em"
            ]
            [ text "MENU" ]
        , -- Prev icon (rewind)
          g
            [ transform ("translate(" ++ String.fromFloat (wheelCx - wheelR + 26) ++ "," ++ String.fromFloat (wheelCy - 5) ++ ")")
            ]
            [ rect [ x "0", y "0", width "2", height "10", rx "0.5", fill "#999999" ] []
            , polygon [ points "6,0 12,5 6,10", fill "#999999" ] []
            , polygon [ points "12,0 18,5 12,10", fill "#999999" ] []
            ]
        , -- Next icon (fast-forward)
          g
            [ transform ("translate(" ++ String.fromFloat (wheelCx + wheelR - 44) ++ "," ++ String.fromFloat (wheelCy - 5) ++ ")")
            ]
            [ polygon [ points "0,0 6,5 0,10", fill "#999999" ] []
            , polygon [ points "6,0 12,5 6,10", fill "#999999" ] []
            , rect [ x "12", y "0", width "2", height "10", rx "0.5", fill "#999999" ] []
            ]
        , -- Play/Pause icon
          if model.isPlaying then
            g
                [ transform ("translate(" ++ String.fromFloat (wheelCx - 7) ++ "," ++ String.fromFloat (wheelCy + wheelR - 20) ++ ")")
                ]
                [ rect [ x "0", y "0", width "2.5", height "10", rx "0.5", fill "#999999" ] []
                , rect [ x "5.5", y "0", width "2.5", height "10", rx "0.5", fill "#999999" ] []
                ]

          else
            g
                [ transform ("translate(" ++ String.fromFloat (wheelCx - 5) ++ "," ++ String.fromFloat (wheelCy + wheelR - 20) ++ ")")
                ]
                [ polygon [ points "0,0 10,5 0,10", fill "#999999" ] []
                ]
        , -- Center button
          circle
            [ cx (String.fromFloat wheelCx)
            , cy (String.fromFloat wheelCy)
            , r (String.fromFloat centerR)
            , fill "url(#wheelCenterGradient)"
            , stroke "#BBBBBB"
            , strokeWidth "1"
            ]
            []
        , -- Center button highlight
          circle
            [ cx (String.fromFloat wheelCx)
            , cy (String.fromFloat wheelCy)
            , r (String.fromFloat (centerR - 3))
            , fill "url(#centerBtnHighlight)"
            , pointerEvents "none"
            ]
            []
        ]


playIconPoints : Float -> Float -> Float -> String
playIconPoints x_ y_ s =
    String.fromFloat x_ ++ "," ++ String.fromFloat y_
        ++ " " ++ String.fromFloat (x_ + s) ++ "," ++ String.fromFloat (y_ + s / 2)
        ++ " " ++ String.fromFloat x_ ++ "," ++ String.fromFloat (y_ + s)
