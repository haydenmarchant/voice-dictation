-- TRIGGER KEY: hold it to record, let go to transcribe. Change these two together.
--   Right Option  61  "alt"      Left Option    58  "alt"
--   Right Command 54  "cmd"      Right Control  62  "ctrl"
--   Right Shift   60  "shift"    Fn             63  "fn"
local TRIGGER_KEYCODE = 61
local TRIGGER_FLAG = "alt"

local FFMPEG = "/opt/homebrew/bin/ffmpeg"
local DICTATE_SCRIPT = os.getenv("HOME") .. "/.local/bin/dictate.sh"
local WAV_PATH = "/tmp/dictate.wav"

local recordingTask = nil
local isRecording = false
local recordingAlert = nil
-- Hammerspoon can garbage-collect timers and tasks nothing refers to, so keep them here
local startTimer, transcribeTask, watchdog = nil, nil, nil

local function startRecording()
    if isRecording then return end
    isRecording = true
    -- a non-numeric duration keeps the alert up until it is closed
    recordingAlert = hs.alert.show("Recording...", "indefinite")

    os.remove(WAV_PATH)
    recordingTask = hs.task.new(FFMPEG, function() end, {
        "-f", "avfoundation",
        "-i", ":0",
        "-ar", "16000",
        "-ac", "1",
        "-y",
        WAV_PATH
    })
    recordingTask:start()
end

local function stopAndTranscribe()
    if not isRecording then return end
    isRecording = false
    hs.alert.closeSpecific(recordingAlert)
    local transcribingAlert = hs.alert.show("Transcribing...", "indefinite")

    if recordingTask and recordingTask:isRunning() then
        recordingTask:interrupt()
    end

    -- safety net: never leave the message on screen for more than a minute
    watchdog = hs.timer.doAfter(60, function()
        hs.alert.closeSpecific(transcribingAlert)
    end)

    startTimer = hs.timer.doAfter(0.25, function()
        transcribeTask = hs.task.new("/bin/zsh", function(exitCode, stdOut, stdErr)
            hs.alert.closeSpecific(transcribingAlert)
            if exitCode == 0 and stdOut and #stdOut > 0 then
                hs.eventtap.keyStroke({ "cmd" }, "v")
            else
                hs.alert.show("Nothing transcribed", 1.0)
            end
        end, { DICTATE_SCRIPT, WAV_PATH })
        transcribeTask:start()
    end)
end

-- Hold the trigger key to record; release to transcribe & paste
rightOptTap = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(event)
    local keyCode = event:getKeyCode()
    local flags = event:getFlags()

    if keyCode == TRIGGER_KEYCODE then
        if flags[TRIGGER_FLAG] then
            startRecording()
        else
            stopAndTranscribe()
        end
    end
    return false
end)
rightOptTap:start()

