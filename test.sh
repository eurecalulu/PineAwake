#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
swiftc -DTEST App.swift Language.swift Power.swift Panel.swift TreeButton.swift Winter.swift Tests.swift -o build/PineAwakeTest
build/PineAwakeTest "$@"
if pmset -g assertions | grep 'PineAwakeTest.*PreventUserIdle'; then exit 1; fi
