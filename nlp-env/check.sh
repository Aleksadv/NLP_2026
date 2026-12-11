#!/bin/sh
set -eu
for exe in rustc ldc2 julia gnatmake runghc guile ocaml swipl lua perl odin scalac scala escript elixir kotlinc kotlin java nim ruby groovy dotnet swift; do
    command -v "$exe" >/dev/null || { echo "Не найдена команда: $exe" >&2; exit 1; }
done
# Exercise the relocated toolchains, the non-system loader paths and JVM.
julia -e 'println("Julia ", VERSION)'
nim --version
odin version
dotnet fsi --help >/dev/null
swift --version
groovy -e 'assert 1 + 1 == 2'
kotlinc -version
echo 'Команды всех 20 языков доступны.'
