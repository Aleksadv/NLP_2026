#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
action=${1:-shell}
case "$action" in shell|check|verify|stop) ;; *) echo 'Использование: sh nlp.sh [shell|check|verify|stop]' >&2; exit 2;; esac
command -v docker >/dev/null || { echo 'Не найден docker. Установите Docker Desktop и повторите команду.' >&2; exit 1; }
if ! docker info >/dev/null 2>&1; then
    if [ "$(uname -s)" = Darwin ] && [ "$action" != stop ]; then
        open -a Docker || exit 1
        echo 'Ожидаю запуска Docker Desktop…'
        n=0
        until docker info >/dev/null 2>&1; do
            n=$((n+1)); [ "$n" -lt 90 ] || { echo 'Docker не ответил. Проверьте Docker Desktop и docker context show.' >&2; exit 1; }
            sleep 2
        done
    else echo 'Запустите Docker и повторите команду.' >&2; exit 1; fi
fi
project=$(printf '%s' "$root" | cksum | awk '{print $1}')
name="nlp-lessons-$project"
image="nlp-unified:course-v1"
if docker container inspect "$name" >/dev/null 2>&1; then
    label=$(docker inspect -f '{{index .Config.Labels "nlp.course.root"}}' "$name")
    [ "$label" = "$root" ] || { echo "Имя $name занято другим контейнером." >&2; exit 1; }
    if [ "$action" = stop ]; then docker stop "$name"; exit; fi
    if [ "$(docker inspect -f '{{.State.Running}}' "$name")" != true ]; then docker start "$name" >/dev/null; fi
else
    [ "$action" != stop ] || exit 0
    if ! docker image inspect "$image" >/dev/null 2>&1; then
        echo 'Первая сборка общего образа для 20 языков. Потребуется интернет.'
        docker build -t "$image" "$root/nlp-env"
    fi
    docker run -d --init --name "$name" --label "nlp.course.root=$root" \
      --mount "type=bind,source=$root,target=/work" -w /work \
      --entrypoint /bin/sleep "$image" infinity >/dev/null
fi
case "$action" in
  check) exec docker exec "$name" sh /usr/local/bin/nlp-check ;;
  verify) exec docker exec "$name" python3 /work/nlp-env/verify.py ;;
  shell)
    echo "Общее окружение: $name. Корень проекта: /work. Выйти: exit."
    if [ -t 0 ] && [ -t 1 ]; then exec docker exec -it -w /work "$name" bash; fi
    exec docker exec -i -w /work "$name" bash ;;
esac
