// Runs before the page's own scripts (a "before" step). Keeps what the self-test packed: it watches the bytes that the module
// writes into GameMaker's buffers, and takes them when the test logs "  out <name> <size> <checksum>".
(function () {
    var files = window.gmcFiles = {}, parts = [], total = 0;
    var instantiate = WebAssembly.instantiate, Instance = WebAssembly.Instance, log = console.log, memory = null;
    function watch(imports) {
        for (var m in imports) if (imports[m].gmc_written) (function (o) {
            var written = o.gmc_written;
            o.gmc_written = function (p, n) {
                parts.push(new Uint8Array(memory.buffer, p, n).slice()); total += n;
                while (parts.length > 1 && total - parts[0].length > 2000000) total -= parts.shift().length;
                return written(p, n);
            };
        })(imports[m]);
    }
    function started(r) { memory = (r.instance || r).exports.memory; return r; }
    WebAssembly.instantiate = function (module, imports) { watch(imports); return instantiate.call(WebAssembly, module, imports).then(started); };
    WebAssembly.Instance = function (module, imports) { watch(imports); return started(new Instance(module, imports)); };
    console.log = function (text) {
        var m = /  out (gmcompress_autotest_\S+) (\d+) /.exec(text);
        if (m && total >= +m[2]) {
            var all = new Uint8Array(total), at = 0;
            parts.forEach(function (x) { all.set(x, at); at += x.length; });
            files[m[1]] = all.slice(total - m[2]);
            parts = []; total = 0;
        }
        return log.apply(console, arguments);
    };
    window.gmcFile = function (name) {
        var b = files[name], s = '';
        for (var i = 0; i < b.length; i += 32768) s += String.fromCharCode.apply(null, b.subarray(i, i + 32768));
        return btoa(s);
    };
})();
