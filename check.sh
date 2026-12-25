#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p .build
swiftc Sources/Core/MediaMonitor/ShortSoundFilter.swift Checks/main.swift -o .build/gate-check
for ms in 20 500 800 1000 1500 2000; do .build/gate-check -ShortSoundMilliseconds "$ms"; done
swiftc Sources/Core/MediaMonitor/{ShortSoundFilter,MediaMonitorProtocol}.swift Sources/Core/StateManager/*.swift Checks/Playback/main.swift -o .build/playback-check
.build/playback-check -ShortSoundMilliseconds 1000
