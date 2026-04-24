module Model exposing
    ( Model
    , Track
    , demoTrack
    , init
    )


{-| Single source of truth for the entire iPod state.
All animation and rendering derives from this record.
-}
type alias Model =
    { currentTime : Float -- seconds since program start (for animation)
    , startTime : Float -- Unix timestamp when app started
    , isPlaying : Bool
    , track : Track
    , playbackProgress : Float -- 0.0 to 1.0
    , marqueeEnabled : Bool
    , showLoader : Bool
    , loaderProgress : Float -- 0.0 to 1.0
    , screenOn : Bool
    , rating : Int -- 0 to 5 stars
    , trackNumber : Int -- current track index
    , totalTracks : Int -- total tracks in playlist
    }


type alias Track =
    { title : String
    , artist : String
    , album : String
    , duration : Float -- seconds
    }


demoTrack : Track
demoTrack =
    { title = "The Way You Make Me Feel"
    , artist = "Michael Jackson"
    , album = "Bad"
    , duration = 298.0
    }


init : Model
init =
    { currentTime = 0
    , startTime = 0
    , isPlaying = True
    , track = demoTrack
    , playbackProgress = 0.3
    , marqueeEnabled = True
    , showLoader = False
    , loaderProgress = 0
    , screenOn = True
    , rating = 4
    , trackNumber = 3
    , totalTracks = 12
    }
