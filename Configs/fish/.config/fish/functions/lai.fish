function lai --description 'OpenCode on the local model, sandboxed to the current folder; `lai down` stops it'
    if test "$argv[1]" = down
        docker compose -f ~/ai/compose.yaml down
        return
    end
    # the dictation server and llama don't both fit in VRAM
    docker compose -f ~/ai/compose.yaml rm -sf asr >/dev/null 2>&1
    WORKSPACE=$PWD docker compose -f ~/ai/compose.yaml run --rm agent $argv
end
