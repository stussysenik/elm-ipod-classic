module Main exposing (main)

import Browser
import Export
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (..)
import Json.Decode as D
import Model exposing (Model)
import Task
import Time
import View


{-| Top-level program wiring.
-}
type Msg
    = Tick Time.Posix
    | InitTime Time.Posix
    | ToggleMarquee
    | TogglePlay
    | RequestSvgExport
    | RequestGifExport
    | SvgExportReady String


init : () -> ( Model, Cmd Msg )
init _ =
    ( Model.init, Task.perform InitTime Time.now )


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Tick posix ->
            let
                t =
                    Time.posixToMillis posix |> toFloat |> (\ms -> ms / 1000)

                newCurrentTime =
                    Basics.max 0 (t - model.startTime)

                deltaTime =
                    newCurrentTime - model.currentTime

                newProgress =
                    if model.isPlaying then
                        Basics.min 1 (model.playbackProgress + deltaTime / model.track.duration)

                    else
                        model.playbackProgress
            in
            ( { model
                | currentTime = newCurrentTime
                , playbackProgress = newProgress
              }
            , Cmd.none
            )

        InitTime posix ->
            let
                t =
                    Time.posixToMillis posix |> toFloat |> (\ms -> ms / 1000)
            in
            ( { model | startTime = t }, Cmd.none )

        ToggleMarquee ->
            ( { model | marqueeEnabled = not model.marqueeEnabled }, Cmd.none )

        TogglePlay ->
            ( { model | isPlaying = not model.isPlaying }, Cmd.none )

        RequestSvgExport ->
            ( model, Export.requestSvgString () )

        RequestGifExport ->
            ( model
            , Export.requestGifFrames
                { startTime = 0
                , endTime = 2
                , fps = 12
                }
            )

        SvgExportReady _ ->
            -- Handled by JS shim; Elm ignores the string for now
            ( model, Cmd.none )


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.batch
        [ Time.every 16 Tick -- ~60fps
        , Export.svgStringReceived SvgExportReady
        ]


view : Model -> Html Msg
view model =
    div
        [ style "display" "flex"
        , style "flex-direction" "column"
        , style "align-items" "center"
        , style "gap" "16px"
        , style "padding" "24px"
        , style "font-family" "-apple-system, BlinkMacSystemFont, sans-serif"
        , style "background" "#f5f5f7"
        , style "min-height" "100vh"
        ]
        [ h1 [ style "font-size" "18px", style "color" "#333" ] [ text "iPod Classic 2008 — Vector Engine" ]
        , div
            [ style "width" "420px"
            , style "max-width" "100%"
            , style "filter" "drop-shadow(0 20px 40px rgba(0,0,0,0.2))"
            ]
            [ View.view model ]
        , div
            [ style "display" "flex"
            , style "gap" "12px"
            , style "flex-wrap" "wrap"
            , style "justify-content" "center"
            ]
            [ button [ onClick TogglePlay ] [ text (if model.isPlaying then "Pause" else "Play") ]
            , button [ onClick ToggleMarquee ] [ text (if model.marqueeEnabled then "Marquee Off" else "Marquee On") ]
            , button [ onClick RequestSvgExport ] [ text "Export SVG" ]
            , button [ onClick RequestGifExport ] [ text "Export GIF (2s)" ]
            ]
        , div
            [ style "font-size" "12px"
            , style "color" "#888"
            ]
            [ text ("Time: " ++ String.fromFloat (toFloat (round (model.currentTime * 10)) / 10) ++ "s") ]
        ]


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , subscriptions = subscriptions
        , view = view
        }
