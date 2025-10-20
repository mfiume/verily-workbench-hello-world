# Strategies for Protecting Code in Public Verily Workbench Repos

## Overview

You can keep your Verily Workbench repository **public** (satisfying the requirement) while protecting proprietary code through various obfuscation and compilation techniques.

## Strategy 1: Compiled Native Binaries (Recommended)

### Using `pkg` for Node.js

Compile your Node.js code into a native binary that's very difficult to reverse-engineer.

**Setup:**

```bash
# Install pkg
npm install -g pkg

# Create your protected app
cd protected-app
npm init -y
npm install express

# Write your proprietary code in app.js
# Then compile to binary
pkg app.js --targets node20-linux-x64 --output protected-server
```

**In your Workbench app:**

```json
// .devcontainer/devcontainer.json
{
  "name": "Protected App",
  "image": "node:20-bullseye",
  "runArgs": ["--network=app-network", "--name=application-server"],
  "forwardPorts": [3000],
  "postStartCommand": "/workspace/bin/protected-server"
}
```

**Repository structure:**
```
your-app/
├── .devcontainer/
│   ├── devcontainer.json
│   └── post-startup.sh
├── bin/
│   └── protected-server       # Compiled binary (hard to reverse)
├── README.md
└── LICENSE
```

**Pros:**
- ✅ Very difficult to reverse-engineer
- ✅ No source code exposed
- ✅ Native performance
- ✅ All logic is protected

**Cons:**
- ⚠️ Platform-specific (compile for linux-x64 for Workbench)
- ⚠️ Larger file sizes

---

## Strategy 2: JavaScript Obfuscation

Use heavy obfuscation to make JavaScript extremely difficult to read.

**Setup:**

```bash
npm install --save-dev javascript-obfuscator
```

**Build script:**

```javascript
// obfuscate.js
const JavaScriptObfuscator = require('javascript-obfuscator');
const fs = require('fs');

const sourceCode = fs.readFileSync('src/proprietary-logic.js', 'utf8');

const obfuscatedCode = JavaScriptObfuscator.obfuscate(sourceCode, {
  compact: true,
  controlFlowFlattening: true,
  controlFlowFlatteningThreshold: 1,
  deadCodeInjection: true,
  deadCodeInjectionThreshold: 1,
  debugProtection: true,
  debugProtectionInterval: 4000,
  disableConsoleOutput: true,
  identifierNamesGenerator: 'hexadecimal',
  log: false,
  numbersToExpressions: true,
  renameGlobals: false,
  selfDefending: true,
  simplify: true,
  splitStrings: true,
  splitStringsChunkLength: 5,
  stringArray: true,
  stringArrayCallsTransform: true,
  stringArrayEncoding: ['rc4'],
  stringArrayIndexShift: true,
  stringArrayRotate: true,
  stringArrayShuffle: true,
  stringArrayWrappersCount: 5,
  stringArrayWrappersChainedCalls: true,
  stringArrayWrappersParametersMaxCount: 5,
  stringArrayWrappersType: 'function',
  stringArrayThreshold: 1,
  transformObjectKeys: true,
  unicodeEscapeSequence: false
});

fs.writeFileSync('dist/proprietary-logic.obfuscated.js', obfuscatedCode.getObfuscatedCode());
```

**Usage in app:**

```javascript
// server.js (public)
const express = require('express');
const proprietaryLogic = require('./dist/proprietary-logic.obfuscated.js');

const app = express();
// Use the obfuscated code
app.get('/api/protected', proprietaryLogic.handleRequest);
```

**Pros:**
- ✅ Still JavaScript (no compilation needed)
- ✅ Very difficult to read/understand
- ✅ Anti-debugging features
- ✅ Self-defending code

**Cons:**
- ⚠️ Can still be deobfuscated with effort
- ⚠️ Performance overhead
- ⚠️ Harder to debug

---

## Strategy 3: WebAssembly (WASM)

Compile sensitive logic to WebAssembly, which is very difficult to reverse-engineer.

**Setup (using C/C++ or Rust):**

```bash
# Install Emscripten
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk
./emsdk install latest
./emsdk activate latest

# Compile C code to WASM
emcc proprietary.c -o proprietary.wasm -s STANDALONE_WASM
```

**Or use AssemblyScript (TypeScript-like):**

```bash
npm install --save-dev assemblyscript

# Write TypeScript-like code, compile to WASM
npm run asbuild
```

**Usage in Node.js:**

```javascript
const fs = require('fs');

// Load WASM module
const wasmBuffer = fs.readFileSync('./proprietary.wasm');
WebAssembly.instantiate(wasmBuffer).then(wasmModule => {
  // Use your protected functions
  const result = wasmModule.instance.exports.protectedFunction(input);
});
```

**Pros:**
- ✅ Binary format (very hard to reverse)
- ✅ Near-native performance
- ✅ Strong protection
- ✅ Cross-platform

**Cons:**
- ⚠️ Requires learning WASM toolchain
- ⚠️ More complex setup

---

## Strategy 4: Private npm Package with Token

Keep proprietary code in a **private npm package**, reference it in public repo.

**Setup:**

1. Create private npm package (on npm or GitHub Packages)
2. Publish your proprietary code there
3. In public repo, install via token

**package.json in public repo:**

```json
{
  "dependencies": {
    "@your-org/proprietary-logic": "^1.0.0"
  }
}
```

**.npmrc (not committed, or encrypted):**

```
//registry.npmjs.org/:_authToken=${NPM_TOKEN}
```

**In devcontainer:**

```json
{
  "containerEnv": {
    "NPM_TOKEN": "${localEnv:NPM_TOKEN}"
  },
  "postCreateCommand": "npm install"
}
```

**Pros:**
- ✅ True privacy for proprietary code
- ✅ Normal npm workflow
- ✅ Easy to update

**Cons:**
- ⚠️ Requires npm token management
- ⚠️ Users need access to private package
- ⚠️ Token security concerns

---

## Strategy 5: Encrypted Code with Runtime Decryption

Encrypt your sensitive code, decrypt at runtime.

**Setup:**

```javascript
// encrypt.js (run locally, don't commit)
const crypto = require('crypto');
const fs = require('fs');

const algorithm = 'aes-256-cbc';
const key = crypto.randomBytes(32);
const iv = crypto.randomBytes(16);

const sourceCode = fs.readFileSync('proprietary.js', 'utf8');
const cipher = crypto.createCipheriv(algorithm, key, iv);
let encrypted = cipher.update(sourceCode, 'utf8', 'hex');
encrypted += cipher.final('hex');

fs.writeFileSync('proprietary.encrypted', encrypted);
console.log('Key (store securely):', key.toString('hex'));
console.log('IV:', iv.toString('hex'));
```

**Runtime decryption:**

```javascript
// server.js
const crypto = require('crypto');
const fs = require('fs');

function loadProtectedCode() {
  const algorithm = 'aes-256-cbc';
  const key = Buffer.from(process.env.DECRYPT_KEY, 'hex');
  const iv = Buffer.from(process.env.DECRYPT_IV, 'hex');

  const encrypted = fs.readFileSync('./proprietary.encrypted', 'utf8');
  const decipher = crypto.createDecipheriv(algorithm, key, iv);
  let decrypted = decipher.update(encrypted, 'hex', 'utf8');
  decrypted += decipher.final('utf8');

  // Evaluate the code
  const module = { exports: {} };
  eval(decrypted);
  return module.exports;
}

const proprietaryLogic = loadProtectedCode();
```

**Pros:**
- ✅ Encrypted file in repo
- ✅ Requires key to decrypt
- ✅ Flexible approach

**Cons:**
- ⚠️ Key management critical
- ⚠️ eval() is dangerous
- ⚠️ Can be dumped from memory

---

## Strategy 6: Hybrid Approach (Recommended)

Combine multiple strategies for maximum protection:

1. **Public shell**: Dev container config + basic UI in public repo
2. **Protected core**: Compiled binary or obfuscated code
3. **Encrypted secrets**: Runtime decryption for API keys/config
4. **Private packages**: For shared libraries

**Example structure:**

```
your-workbench-app/
├── .devcontainer/
│   ├── devcontainer.json           # Public
│   └── post-startup.sh             # Public
├── bin/
│   └── core-logic                  # Compiled binary (hard to reverse)
├── encrypted/
│   └── config.enc                  # Encrypted configuration
├── public/
│   └── index.html                  # Public UI
├── server.js                       # Public wrapper (loads protected code)
└── README.md                       # Public docs
```

**server.js (public, but calls protected binary):**

```javascript
const express = require('express');
const { spawn } = require('child_process');

const app = express();

// Spawn protected binary as separate process
const protectedService = spawn('./bin/core-logic', {
  env: {
    ...process.env,
    DECRYPT_KEY: process.env.DECRYPT_KEY
  }
});

// Proxy requests to protected service
app.all('/api/*', (req, res) => {
  // Forward to protected binary via IPC/HTTP
});

app.listen(3000);
```

---

## Practical Example for Your Hello World

Let me create a version with protected code:

**Structure:**
```
verily-workbench-hello-world/
├── .devcontainer/
│   ├── devcontainer.json
│   └── post-startup.sh
├── bin/
│   └── protected-server            # Compiled binary (proprietary logic)
├── app/
│   └── public/
│       └── index.html
└── README.md                       # Instructions (no source code exposed)
```

The binary contains all your proprietary logic, and the public repo just has:
- Dev container configuration
- Compiled binary (very hard to reverse)
- Static assets
- Documentation

---

## Comparison Matrix

| Strategy | Protection Level | Complexity | Performance | Reversible? |
|----------|-----------------|------------|-------------|-------------|
| Native Binary (pkg) | ⭐⭐⭐⭐⭐ | Medium | Excellent | Very Hard |
| Obfuscation | ⭐⭐⭐ | Low | Good | Possible |
| WebAssembly | ⭐⭐⭐⭐⭐ | High | Excellent | Very Hard |
| Private npm | ⭐⭐⭐⭐⭐ | Medium | Excellent | No (not in repo) |
| Encryption | ⭐⭐⭐⭐ | Medium | Good | Hard |
| Hybrid | ⭐⭐⭐⭐⭐ | High | Excellent | Very Hard |

---

## Recommendation

For most use cases, I recommend **Strategy 1 (Compiled Binary with pkg)** because:

1. ✅ Very difficult to reverse-engineer
2. ✅ Relatively simple to set up
3. ✅ Good performance
4. ✅ Works great with Verily Workbench
5. ✅ Public repo compliance ✓

Want me to create a protected version of your Hello World app using compiled binaries?
