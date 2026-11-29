'use strict';
// Test fixture: isolated container only; does not import WA or access databases.
const assert = require('node:assert/strict');
const net = require('node:net');
const http = require('node:http');
const { spawn } = require('node:child_process');
const path = require('node:path');
const guards = path.resolve(__dirname, '../scripts/network-guards.cjs');
const { CSP } = require(guards);

async function main() {
    assert.match(CSP, /connect-src 'self'/);
    assert.match(CSP, /form-action 'self'/);
    assert.match(CSP, /dompurify\/3\.4\.14\/purify\.min\.js/);
    const code = `
        const assert = require('node:assert/strict');
        const net = require('node:net');
        const http = require('node:http');
        // Map the requested fixture port to a free ephemeral port, while asserting
        // that the guard really supplies the required 8080/loopback arguments.
        const realListen = net.Server.prototype.listen;
        net.Server.prototype.listen = function (port, host, callback) {
            assert.equal(port, 8080);
            assert.equal(host, '127.0.0.1');
            return realListen.call(this, 0, host, callback);
        };
        net.Socket.prototype.connect = function (...args) {
            assert.equal(args[0].host, '127.0.0.1');
            assert.equal(args[0].port, 3307);
            return this;
        };
        require(${JSON.stringify(guards)}).installNetworkGuards();
        assert.ok(new net.Socket().connect({host: '127.0.0.1', port: 3307}));
        assert.throws(() => require('node:child_process').spawn('not-run'), /child process blocked/);
        assert.throws(() => require('node:dns').lookup('example.invalid', () => {}), /DNS operation blocked/);
        assert.throws(() => require('node:dns').promises.resolve('example.invalid'), /DNS operation blocked/);
        assert.throws(() => new (require('node:dns').Resolver)().resolve4('example.invalid', () => {}), /DNS operation blocked/);
        for (const host of ['1.1.1.1', '::1', 'localhost']) {
            assert.throws(() => net.connect(3307, host), /blocked/);
        }
        assert.throws(() => net.connect(443, '127.0.0.1'), /blocked/);
        assert.throws(() => net.createServer().listen(8081, () => {}), /listener/);
        assert.throws(() => net.createServer().listen(8080, '0.0.0.0', () => {}), /listener/);
        const server = http.createServer((req, res) => res.end('fixture'));
        server.listen('8080', () => {
            assert.equal(server.address().address, '127.0.0.1');
            console.log('READY ' + server.address().port);
        });
    `;
    const child = spawn(process.execPath, ['-e', code], { stdio: ['ignore', 'pipe', 'pipe'] });
    try {
        const fixturePort = await new Promise((resolve, reject) => {
            const timer = setTimeout(() => reject(new Error('Fixture startup timeout')), 5000);
            let output = '';
            child.stdout.on('data', data => {
                output += data.toString();
                const match = output.match(/READY (\d+)/);
                if (match) {
                    clearTimeout(timer);
                    resolve(Number(match[1]));
                }
            });
            child.stderr.on('data', data => process.stderr.write(data));
            child.once('exit', code => {
                clearTimeout(timer);
                reject(new Error(`Fixture exited: ${code}`));
            });
        });
        await new Promise((resolve, reject) => {
            http.get('http://127.0.0.1:' + fixturePort + '/', response => {
                try {
                    assert.equal(response.statusCode, 200);
                    assert.equal(response.headers['content-security-policy'], CSP);
                    assert.equal(response.headers['referrer-policy'], 'no-referrer');
                    assert.equal(response.headers['x-dns-prefetch-control'], 'off');
                    response.resume();
                    response.on('end', resolve);
                } catch (error) { reject(error); }
            }).on('error', reject);
        });
        console.log('PASS: six negative connection/listener assertions; four child/DNS denials; permitted DB argument delegation; actual loopback fixture; three response headers.');
    } finally { child.kill(); }
}
main().catch(error => { console.error(error.message); process.exitCode = 1; });
