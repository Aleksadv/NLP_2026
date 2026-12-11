"""Run each original demo in a temporary directory, including four TCP clients."""
from pathlib import Path
import ast
import json
import os
import shutil
import signal
import socket
import subprocess as sp
import sys
import tempfile
import time
import xml.etree.ElementTree as ET

ROOT = Path('/work')
THEMES = ['1_threads', '2_algorithms', '3_io', '4_client_server', '5_convert']
LANGS = 'rust d julia ada haskell scheme ocaml prolog lua perl odin scala erlang elixir kotlin nim ruby groovy fsharp swift'.split()
MARKS = ['sold=20 refused=20 left=0', '(1,2)', 'match=true', 'visits=', None, 'y',
         'side=3 row=1 col=2', '[4,7]', 'accepted=3 duplicates=1', '2: груша',
         'line 2: outside file', 'labels=25 pages=2', 'LEGAL 1', 'new=1 total=1',
         '1896 1904', '8,1 / 2,7 ; 6,3 / 4,5', '3,E,1/16', 'records=2', 'items=2', 'items=2']

RUN = [
    'rustc main.rs -o demo && ./demo',
    'ldc2 tiles.d -of=demo && ./demo',
    'julia --threads=4 motion.jl',
    'gnatmake -q -gnat2022 parking.adb && ./parking',
    'runghc Main.hs',
    'guile -s simplify.scm < example.txt',
    'ocaml square.ml < matrix.txt',
    'swipl -q -s sum.pl < numbers.txt',
    'lua ballots.lua ballots.txt && cat report.txt',
    'perl excerpt.pl < answers.txt && cat excerpt.txt',
    'odin run index.odin -file -- data.bin index.txt',
    'scalac Labels.scala && scala Labels products.tsv && cat labels.txt',
    'escript reversi.escript server',
    'elixir segments.exs server',
    'kotlinc Years.kt -d years.jar && kotlin -classpath years.jar YearsKt server',
    'nim c -o:booklet booklet.nim && ./booklet server',
    'ruby melody.rb tune.abc && cat notes.csv',
    'groovy journal.groovy events.jsonl && cat events.json',
    'dotnet fsi catalog.fsx products.tsv && cat catalog.xml',
    'swift catalog.swift products.json && cat catalog.html',
]
CLIENT = {
    12: 'escript reversi.escript "$(cat board.txt)" B 3 4',
    13: 'elixir segments.exs 0 0 4 4\nelixir segments.exs 0 4 4 0',
    14: 'kotlin -classpath years.jar YearsKt 1896 1904\nkotlin -classpath years.jar YearsKt 2004 2000',
    15: './booklet 8\n./booklet 5',
}

def command(script, directory):
    p = sp.run(['sh','-ec',script], cwd=directory, text=True, capture_output=True, timeout=300)
    if p.returncode:
        raise RuntimeError((p.stderr+'\n'+p.stdout)[-2000:])
    return p.stdout

def network(directory, port, index):
    # Readiness is an actual connection; each demo tolerates an empty session.
    with tempfile.TemporaryFile(mode='w+') as log:
        proc = sp.Popen(['sh','-ec',RUN[index]], cwd=directory, start_new_session=True,
                        stdout=log, stderr=sp.STDOUT)
        try:
            for _ in range(600):
                if proc.poll() is not None:
                    log.seek(0)
                    raise RuntimeError(log.read()[-2000:] or 'server exited')
                try:
                    with socket.create_connection(('127.0.0.1',port),timeout=.2): pass
                    break
                except OSError: time.sleep(.25)
            else: raise RuntimeError('Сервер не открыл порт '+str(port))
            return command(CLIENT[index],directory)
        finally:
            try: os.killpg(proc.pid,signal.SIGTERM)
            except ProcessLookupError: pass
            try: proc.wait(timeout=5)
            except sp.TimeoutExpired:
                os.killpg(proc.pid,signal.SIGKILL)
                proc.wait()

def validate(index, output, directory):
    if MARKS[index] and MARKS[index] not in output:
        raise ValueError('Не найдено '+repr(MARKS[index])+': '+output[-500:])
    if index==4:
        board=[ast.literal_eval(row) for row in output.strip().splitlines()]
        cells=sorted((n,r,c) for r,row in enumerate(board) for c,n in enumerate(row))
        if (len(board)!=5 or any(len(row)!=5 for row in board) or
            [n for n,_,_ in cells]!=list(range(1,26)) or
            any(sorted((abs(r-u),abs(c-v)))!=[1,2] for (_,r,c),(_,u,v) in zip(cells,cells[1:]))):
            raise ValueError('Некорректный маршрут коня')
    if index==17 and len(json.loads((directory/'events.json').read_text()))!=2:
        raise ValueError('JSON: ожидалось две записи')
    if index==18 and len(ET.parse(directory/'catalog.xml').findall('item'))!=2:
        raise ValueError('XML: ожидалось два товара')

def main():
    errors = 0
    for i, lang in enumerate(LANGS):
        topic,lesson=divmod(i,4)
        src=ROOT/THEMES[topic]/(str(lesson+1)+'_'+lang)
        try:
            with tempfile.TemporaryDirectory(prefix='nlp-test-') as tmp:
                dest=Path(tmp)/'demo'
                shutil.copytree(src,dest)
                output=network(dest,5411+lesson,i) if topic==3 else command(RUN[i],dest)
                validate(i,output,dest)
            print('OK  ',src.relative_to(ROOT),flush=True)
        except (OSError,ValueError,RuntimeError,sp.SubprocessError,SyntaxError,ET.ParseError) as err:
            print('FAIL',lang,err,flush=True)
            errors+=1
    print(f'Успешно: {20-errors}/20.')
    return int(bool(errors))

if __name__=='__main__': sys.exit(main())
