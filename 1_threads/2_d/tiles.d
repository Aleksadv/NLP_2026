import core.thread : Thread;
import std.stdio : writeln;
import std.algorithm : sort;
import std.format : format;
immutable image = ["abbaef", "cddcgh", "zzxyca", "zzzwdb"];
string key(size_t i) {
    auto r = 2*(i/3), c = 2*(i%3);
    string s = image[r][c..c+2] ~ image[r+1][c..c+2];
    string[] forms;
    foreach (_; 0..4) {
        forms ~= s;
        s = [s[2], s[0], s[3], s[1]].idup;
    }
    forms.sort;
    return forms[0];
}
Thread worker(size_t lane, string[] keys) {
    return new Thread({ for (size_t i=lane; i<keys.length; i+=2) keys[i]=key(i); });
}
void main() {
    auto keys = new string[6];
    auto pool = [worker(0,keys), worker(1,keys)];
    foreach (w; pool) w.start();
    foreach (w; pool) w.join();
    string[][string] groups;
    foreach (i,k; keys) groups[k] ~= format("(%d,%d)", i/3,i%3);
    foreach (k,g; groups) if (g.length>1) writeln(k, ": ", g);
}
