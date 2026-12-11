class ReaderJSON {
    String s
    int i = 0
    void ws() { while (i<s.length() && " \t\r\n".contains(s.substring(i,i+1))) i++ }
    boolean take(String token) {
        ws()
        if (!s.startsWith(token,i)) return false
        i += token.length(); true
    }
    void prefix(java.util.regex.Pattern p) {
        ws(); def m = p.matcher(s).region(i,s.length())
        if (!m.lookingAt()) throw new IllegalArgumentException("column "+(i+1))
        i = m.end()
    }
    void stringToken() { prefix(~/"(?:[^"\\\x00-\x1f]|\\(?:["\\\/bfnrt]|u[0-9A-Fa-f]{4}))*"/) }
    void need(String t) { if (!take(t)) throw new IllegalArgumentException("expected "+t) }
    void objectBody() {
        if (take('}')) return
        while (true) {
            stringToken(); need(':'); value()
            if (!take(',')) break
        }
        need('}')
    }
    void value() {
        if (take('{')) { objectBody(); return }
        if (take('[')) {
            if (take(']')) return
            value(); while (take(',')) value()
            need(']'); return
        }
        ws()
        if (s.startsWith('"',i)) stringToken()
        else prefix(~/true|false|null|-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?/)
    }
    void record() { need('{'); objectBody(); ws(); if (i!=s.length()) throw new IllegalArgumentException("trailing data") }
}
def rows = []
new File(args[0]).eachLine('UTF-8') { s,n ->
    if (s.trim()) {
        try { new ReaderJSON(s:s).record() }
        catch (IllegalArgumentException ex) { System.err.println("line $n: "+ex.message); System.exit(2) }
        rows << s
    }
}
new File('events.json').setText('['+rows.join(',\n')+']\n','UTF-8')
println "records="+rows.size()
