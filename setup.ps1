$ErrorActionPreference = "Stop"

$Desktop = [Environment]::GetFolderPath("Desktop")
$Root = Join-Path $Desktop "unicode-inpage-ai"

Write-Host ""
Write-Host "Creating UniInPage frontend repository..." -ForegroundColor Cyan
Write-Host ""

if (Test-Path $Root) {
    Remove-Item $Root -Recurse -Force
}

New-Item -ItemType Directory -Path $Root | Out-Null
New-Item -ItemType Directory -Path "$Root\public" | Out-Null
New-Item -ItemType Directory -Path "$Root\src" | Out-Null
New-Item -ItemType Directory -Path "$Root\src\components" | Out-Null

function Write-File {
    param(
        [string]$Path,
        [string]$Content
    )

    $FullPath = Join-Path $Root $Path
    $Directory = Split-Path $FullPath -Parent

    if (!(Test-Path $Directory)) {
        New-Item -ItemType Directory -Path $Directory -Force | Out-Null
    }

    Set-Content -Path $FullPath -Value $Content -Encoding UTF8
}

Write-File "package.json" @'
{
  "name": "unicode-inpage-ai",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "lucide-react": "^0.468.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.4",
    "vite": "^6.0.5"
  }
}
'@

Write-File "vite.config.js" @'
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173
  }
});
'@

Write-File "index.html" @'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="description" content="AI-powered Unicode and InPage text conversion tool." />
    <meta name="theme-color" content="#0b1020" />
    <title>Unicode ↔ InPage AI Converter</title>
  </head>

  <body>
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
'@

Write-File ".gitignore" @'
node_modules/
dist/
.vite/
.env
.env.local
.env.development.local
.env.test.local
.env.production.local
npm-debug.log*
yarn-debug.log*
yarn-error.log*
pnpm-debug.log*
.DS_Store
Thumbs.db
.vscode/
.idea/
*.tmp
*.temp
'@

Write-File "public/favicon.svg" @'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <defs>
    <linearGradient id="g" x1="0" x2="1">
      <stop offset="0%" stop-color="#7c5cff"/>
      <stop offset="100%" stop-color="#23c4ff"/>
    </linearGradient>
  </defs>
  <rect width="100" height="100" rx="24" fill="#0b1020"/>
  <path d="M27 30h46M27 50h46M27 70h28"
    stroke="url(#g)"
    stroke-width="8"
    stroke-linecap="round"/>
  <circle cx="72" cy="70" r="7" fill="#23c4ff"/>
</svg>
'@

Write-File "src/main.jsx" @'
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";
import "./styles.css";

ReactDOM.createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
'@

Write-File "src/App.jsx" @'
import { useState } from "react";
import Header from "./components/Header";
import Converter from "./components/Converter";
import History from "./components/History";
import Footer from "./components/Footer";

function App() {
  const [darkMode, setDarkMode] = useState(true);
  const [history, setHistory] = useState([]);

  const addHistory = (item) => {
    setHistory((current) => [
      item,
      ...current.filter(
        (entry) =>
          entry.input !== item.input ||
          entry.direction !== item.direction
      )
    ].slice(0, 10));
  };

  return (
    <div className={darkMode ? "app dark" : "app light"}>
      <Header
        darkMode={darkMode}
        setDarkMode={setDarkMode}
      />

      <main>
        <section className="hero">
          <div className="hero-badge">
            <span className="status-dot"></span>
            AI-Ready Text Conversion
          </div>

          <h1>
            Unicode <span>↔</span> InPage
          </h1>

          <p>
            Convert Urdu text between Unicode and InPage formats
            with a fast, clean and intelligent workspace.
          </p>
        </section>

        <Converter onConvert={addHistory} />

        <History
          history={history}
          onClear={() => setHistory([])}
        />
      </main>

      <Footer />
    </div>
  );
}

export default App;
'@

Write-File "src/components/Header.jsx" @'
import { Moon, Sun, Sparkles, Github } from "lucide-react";

function Header({ darkMode, setDarkMode }) {
  return (
    <header className="header">
      <div className="header-inner">
        <div className="brand">
          <div className="brand-icon">
            <Sparkles size={19} />
          </div>

          <div>
            <div className="brand-name">UniInPage</div>
            <div className="brand-subtitle">AI Text Converter</div>
          </div>
        </div>

        <nav className="header-actions">
          <a
            href="https://github.com/"
            target="_blank"
            rel="noreferrer"
            className="github-link"
          >
            <Github size={18} />
            <span>GitHub</span>
          </a>

          <button
            className="theme-button"
            onClick={() => setDarkMode(!darkMode)}
            aria-label="Toggle theme"
          >
            {darkMode ? <Sun size={19} /> : <Moon size={19} />}
          </button>
        </nav>
      </div>
    </header>
  );
}

export default Header;
'@

Write-File "src/components/TextPanel.jsx" @'
import { Copy, Download, Trash2 } from "lucide-react";

function TextPanel({
  title,
  type,
  value,
  setValue,
  placeholder,
  readOnly = false,
  onClear
}) {
  const wordCount = value.trim()
    ? value.trim().split(/\s+/).length
    : 0;

  const copyText = async () => {
    if (!value) return;

    try {
      await navigator.clipboard.writeText(value);
    } catch {
      console.warn("Clipboard access unavailable.");
    }
  };

  const downloadText = () => {
    if (!value) return;

    const blob = new Blob([value], {
      type: "text/plain;charset=utf-8"
    });

    const url = URL.createObjectURL(blob);
    const anchor = document.createElement("a");

    anchor.href = url;
    anchor.download = `${type.toLowerCase()}-text.txt`;

    document.body.appendChild(anchor);
    anchor.click();
    anchor.remove();

    URL.revokeObjectURL(url);
  };

  return (
    <div className="text-panel">
      <div className="panel-header">
        <div className="panel-title-wrapper">
          <div className="panel-icon">
            {type === "Unicode" ? "U" : "I"}
          </div>

          <div>
            <h3>{title}</h3>
            <span className="format-label">{type} Format</span>
          </div>
        </div>

        <div className="panel-actions">
          <button
            onClick={copyText}
            disabled={!value}
            title="Copy"
          >
            <Copy size={16} />
          </button>

          <button
            onClick={downloadText}
            disabled={!value}
            title="Download"
          >
            <Download size={16} />
          </button>

          <button
            onClick={onClear}
            disabled={!value}
            title="Clear"
            className="danger-action"
          >
            <Trash2 size={16} />
          </button>
        </div>
      </div>

      <textarea
        value={value}
        onChange={(event) => setValue(event.target.value)}
        readOnly={readOnly}
        placeholder={placeholder}
        spellCheck="false"
        dir="auto"
      />

      <div className="panel-footer">
        <span>{value.length.toLocaleString()} characters</span>
        <span>{wordCount.toLocaleString()} words</span>
      </div>
    </div>
  );
}

export default TextPanel;
'@

Write-File "src/components/Converter.jsx" @'
import { useState } from "react";
import {
  ArrowLeftRight,
  ArrowRight,
  Sparkles,
  Zap,
  RotateCcw
} from "lucide-react";
import TextPanel from "./TextPanel";

function Converter({ onConvert }) {
  const [direction, setDirection] = useState("unicode-to-inpage");
  const [input, setInput] = useState("");
  const [output, setOutput] = useState("");
  const [isConverting, setIsConverting] = useState(false);
  const [copied, setCopied] = useState(false);

  const isUnicodeToInPage =
    direction === "unicode-to-inpage";

  const sourceType = isUnicodeToInPage ? "Unicode" : "InPage";
  const targetType = isUnicodeToInPage ? "InPage" : "Unicode";

  const convertDemo = (text) => {
    if (!text.trim()) return "";

    return `[${targetType} conversion preview]\n\n${text}`;
  };

  const handleConvert = async () => {
    if (!input.trim()) return;

    setIsConverting(true);
    setCopied(false);

    await new Promise((resolve) =>
      setTimeout(resolve, 650)
    );

    const result = convertDemo(input);

    setOutput(result);

    onConvert({
      id: Date.now(),
      input,
      output: result,
      direction,
      timestamp: new Date()
    });

    setIsConverting(false);
  };

  const handleSwap = () => {
    setDirection((current) =>
      current === "unicode-to-inpage"
        ? "inpage-to-unicode"
        : "unicode-to-inpage"
    );

    setInput(output);
    setOutput(input);
    setCopied(false);
  };

  const handleClear = () => {
    setInput("");
    setOutput("");
    setCopied(false);
  };

  const loadExample = () => {
    setInput(
      "یہ ایک مثال ہے۔ آپ یہاں اردو متن لکھ سکتے ہیں۔"
    );
    setOutput("");
  };

  const copyOutput = async () => {
    if (!output) return;

    try {
      await navigator.clipboard.writeText(output);
      setCopied(true);

      setTimeout(() => setCopied(false), 1600);
    } catch {
      console.warn("Clipboard access unavailable.");
    }
  };

  return (
    <section className="converter-section">
      <div className="converter-card">
        <div className="converter-toolbar">
          <div className="direction-switcher">
            <button
              className={
                isUnicodeToInPage
                  ? "direction-button active"
                  : "direction-button"
              }
              onClick={() => {
                setDirection("unicode-to-inpage");
                setInput("");
                setOutput("");
              }}
            >
              Unicode
              <ArrowRight size={15} />
              InPage
            </button>

            <button
              className={
                !isUnicodeToInPage
                  ? "direction-button active"
                  : "direction-button"
              }
              onClick={() => {
                setDirection("inpage-to-unicode");
                setInput("");
                setOutput("");
              }}
            >
              InPage
              <ArrowRight size={15} />
              Unicode
            </button>
          </div>

          <button
            className="swap-button"
            onClick={handleSwap}
          >
            <ArrowLeftRight size={17} />
            <span>Swap</span>
          </button>
        </div>

        <div className="conversion-grid">
          <TextPanel
            title="Input"
            type={sourceType}
            value={input}
            setValue={setInput}
            placeholder={
              isUnicodeToInPage
                ? "Paste or type Unicode Urdu text here..."
                : "Paste your InPage text here..."
            }
            onClear={handleClear}
          />

          <div className="conversion-middle">
            <div className="conversion-arrow">
              <ArrowRight size={20} />
            </div>
          </div>

          <TextPanel
            title="Output"
            type={targetType}
            value={output}
            setValue={setOutput}
            readOnly
            placeholder="Your converted text will appear here..."
            onClear={() => setOutput("")}
          />
        </div>

        <div className="converter-bottom">
          <div className="ai-status">
            <span className="ai-status-icon">
              <Sparkles size={15} />
            </span>

            <div>
              <strong>AI Conversion Engine</strong>
              <span>Frontend demo mode</span>
            </div>
          </div>

          <div className="bottom-actions">
            <button
              className="example-button"
              onClick={loadExample}
            >
              <Zap size={16} />
              Example
            </button>

            <button
              className="reset-button"
              onClick={handleClear}
            >
              <RotateCcw size={16} />
              Clear
            </button>

            <button
              className="convert-button"
              onClick={handleConvert}
              disabled={!input.trim() || isConverting}
            >
              {isConverting ? (
                <>
                  <span className="spinner"></span>
                  Converting...
                </>
              ) : (
                <>
                  <Sparkles size={17} />
                  Convert Text
                </>
              )}
            </button>
          </div>
        </div>

        {output && (
          <div className="result-bar">
            <div>
              <span className="result-dot"></span>
              Conversion preview ready
            </div>

            <button onClick={copyOutput}>
              {copied ? "Copied!" : "Copy output"}
            </button>
          </div>
        )}
      </div>
    </section>
  );
}

export default Converter;
'@

Write-File "src/components/History.jsx" @'
import {
  Clock3,
  Trash2,
  ArrowRight
} from "lucide-react";

function History({ history, onClear }) {
  if (!history.length) {
    return (
      <section className="history-section">
        <div className="section-heading">
          <div>
            <span className="eyebrow">WORKSPACE</span>
            <h2>Recent conversions</h2>
          </div>
        </div>

        <div className="empty-history">
          <Clock3 size={24} />
          <p>Your recent conversions will appear here.</p>
        </div>
      </section>
    );
  }

  return (
    <section className="history-section">
      <div className="section-heading">
        <div>
          <span className="eyebrow">WORKSPACE</span>
          <h2>Recent conversions</h2>
        </div>

        <button
          className="clear-history"
          onClick={onClear}
        >
          <Trash2 size={15} />
          Clear history
        </button>
      </div>

      <div className="history-list">
        {history.map((item) => (
          <div className="history-item" key={item.id}>
            <div className="history-direction">
              <span>
                {item.direction === "unicode-to-inpage"
                  ? "Unicode"
                  : "InPage"}
              </span>

              <ArrowRight size={14} />

              <span>
                {item.direction === "unicode-to-inpage"
                  ? "InPage"
                  : "Unicode"}
              </span>
            </div>

            <p>
              {item.input.length > 100
                ? `${item.input.slice(0, 100)}...`
                : item.input}
            </p>

            <time>
              {item.timestamp.toLocaleTimeString([], {
                hour: "2-digit",
                minute: "2-digit"
              })}
            </time>
          </div>
        ))}
      </div>
    </section>
  );
}

export default History;
'@

Write-File "src/components/Footer.jsx" @'
function Footer() {
  return (
    <footer className="footer">
      <div className="footer-inner">
        <div>
          <strong>UniInPage</strong>
          <span>Unicode ↔ InPage conversion workspace</span>
        </div>

        <div className="footer-right">
          Frontend only · Built with React
        </div>
      </div>
    </footer>
  );
}

export default Footer;
'@

Write-File "src/styles.css" @'
@import url("https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Noto+Naskh+Arabic:wght@400;500;600;700&display=swap");

:root {
  --bg: #070b16;
  --card: rgba(16, 23, 42, .86);
  --border: rgba(255,255,255,.09);
  --text: #f6f7fb;
  --muted: #8993a8;
  --primary: #795cff;
  --secondary: #21c5ff;
  --success: #36d399;
  --danger: #ff647c;
}

* {
  box-sizing: border-box;
}

html {
  scroll-behavior: smooth;
}

body {
  margin: 0;
  min-width: 320px;
  font-family: Inter, system-ui, sans-serif;
  background: var(--bg);
  color: var(--text);
}

button,
textarea {
  font: inherit;
}

button {
  cursor: pointer;
}

button:disabled {
  cursor: not-allowed;
  opacity: .45;
}

a {
  color: inherit;
  text-decoration: none;
}

.app {
  min-height: 100vh;
  background:
    radial-gradient(circle at 15% 5%, rgba(121,92,255,.16), transparent 30%),
    radial-gradient(circle at 90% 10%, rgba(33,197,255,.10), transparent 28%),
    var(--bg);
}

.app.light {
  --bg: #f5f7fb;
  --card: rgba(255,255,255,.92);
  --border: rgba(15,23,42,.09);
  --text: #111827;
  --muted: #6b7280;
  background: #f5f7fb;
}

.header {
  position: sticky;
  top: 0;
  z-index: 50;
  border-bottom: 1px solid var(--border);
  background: rgba(7,11,22,.72);
  backdrop-filter: blur(20px);
}

.light .header {
  background: rgba(255,255,255,.78);
}

.header-inner,
.footer-inner,
main {
  width: min(1180px, calc(100% - 40px));
  margin: auto;
}

.header-inner {
  height: 74px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.brand {
  display: flex;
  align-items: center;
  gap: 11px;
}

.brand-icon {
  width: 38px;
  height: 38px;
  display: grid;
  place-items: center;
  border-radius: 11px;
  color: white;
  background: linear-gradient(135deg,var(--primary),var(--secondary));
}

.brand-name {
  font-size: 15px;
  font-weight: 800;
}

.brand-subtitle {
  margin-top: 2px;
  font-size: 10px;
  color: var(--muted);
  text-transform: uppercase;
}

.header-actions {
  display: flex;
  gap: 8px;
}

.github-link,
.theme-button {
  border: 1px solid var(--border);
  color: var(--muted);
  background: rgba(255,255,255,.025);
}

.github-link {
  height: 38px;
  padding: 0 13px;
  display: flex;
  align-items: center;
  gap: 7px;
  border-radius: 10px;
  font-size: 12px;
  font-weight: 600;
}

.theme-button {
  width: 38px;
  height: 38px;
  display: grid;
  place-items: center;
  border-radius: 10px;
}

.github-link:hover,
.theme-button:hover {
  color: var(--text);
}

.hero {
  padding: 82px 0 45px;
  text-align: center;
}

.hero-badge {
  width: fit-content;
  margin: 0 auto 18px;
  padding: 7px 11px;
  display: flex;
  gap: 7px;
  align-items: center;
  border: 1px solid rgba(121,92,255,.24);
  border-radius: 100px;
  color: #bcb2ff;
  background: rgba(121,92,255,.08);
  font-size: 11px;
  font-weight: 700;
}

.status-dot,
.result-dot {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--success);
}

.hero h1 {
  margin: 0;
  font-size: clamp(42px,7vw,72px);
  line-height: .98;
  letter-spacing: -.065em;
}

.hero h1 span {
  margin: 0 7px;
  background: linear-gradient(100deg,#9b87ff,var(--secondary));
  -webkit-background-clip: text;
  background-clip: text;
  color: transparent;
}

.hero p {
  max-width: 590px;
  margin: 23px auto 0;
  color: var(--muted);
  font-size: 15px;
  line-height: 1.7;
}

.converter-section {
  padding-bottom: 70px;
}

.converter-card {
  border: 1px solid var(--border);
  border-radius: 24px;
  background: var(--card);
  box-shadow: 0 30px 80px rgba(0,0,0,.32);
  overflow: hidden;
}

.converter-toolbar {
  min-height: 70px;
  padding: 14px 18px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-bottom: 1px solid var(--border);
}

.direction-switcher {
  padding: 4px;
  display: flex;
  gap: 3px;
  border: 1px solid var(--border);
  border-radius: 11px;
}

.direction-button {
  min-height: 34px;
  padding: 0 12px;
  display: flex;
  align-items: center;
  gap: 7px;
  border: 0;
  border-radius: 8px;
  color: var(--muted);
  background: transparent;
  font-size: 11px;
  font-weight: 700;
}

.direction-button.active {
  color: white;
  background: linear-gradient(135deg,#785cff,#5e48d4);
}

.swap-button {
  min-height: 37px;
  padding: 0 12px;
  display: flex;
  align-items: center;
  gap: 7px;
  border: 1px solid var(--border);
  border-radius: 10px;
  color: var(--muted);
  background: transparent;
  font-size: 11px;
  font-weight: 600;
}

.conversion-grid {
  padding: 20px;
  display: grid;
  grid-template-columns: minmax(0,1fr) 46px minmax(0,1fr);
  gap: 10px;
}

.text-panel {
  min-width: 0;
  border: 1px solid var(--border);
  border-radius: 17px;
  background: rgba(0,0,0,.13);
  overflow: hidden;
}

.panel-header {
  min-height: 64px;
  padding: 11px 13px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-bottom: 1px solid var(--border);
}

.panel-title-wrapper {
  display: flex;
  align-items: center;
  gap: 10px;
}

.panel-icon {
  width: 31px;
  height: 31px;
  display: grid;
  place-items: center;
  border-radius: 8px;
  color: #c7bfff;
  background: rgba(121,92,255,.12);
  font-size: 13px;
  font-weight: 800;
}

.panel-title-wrapper h3 {
  margin: 0;
  font-size: 12px;
}

.format-label {
  display: block;
  margin-top: 3px;
  color: var(--muted);
  font-size: 9px;
  text-transform: uppercase;
}

.panel-actions {
  display: flex;
  gap: 3px;
}

.panel-actions button {
  width: 29px;
  height: 29px;
  display: grid;
  place-items: center;
  border: 0;
  border-radius: 7px;
  color: var(--muted);
  background: transparent;
}

.text-panel textarea {
  width: 100%;
  height: 310px;
  padding: 20px;
  resize: vertical;
  border: 0;
  outline: none;
  color: var(--text);
  background: transparent;
  font-size: 16px;
  line-height: 1.9;
  font-family: "Noto Naskh Arabic",Inter,sans-serif;
}

.text-panel textarea::placeholder {
  color: #5e687c;
}

.panel-footer {
  padding: 9px 14px;
  display: flex;
  justify-content: space-between;
  border-top: 1px solid var(--border);
  color: var(--muted);
  font-size: 9px;
  text-transform: uppercase;
}

.conversion-middle {
  display: flex;
  align-items: center;
  justify-content: center;
}

.conversion-arrow {
  width: 36px;
  height: 36px;
  display: grid;
  place-items: center;
  border: 1px solid var(--border);
  border-radius: 50%;
  color: #9b87ff;
  background: rgba(121,92,255,.08);
}

.converter-bottom {
  min-height: 76px;
  padding: 13px 20px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  border-top: 1px solid var(--border);
}

.ai-status {
  display: flex;
  align-items: center;
  gap: 9px;
}

.ai-status-icon {
  width: 31px;
  height: 31px;
  display: grid;
  place-items: center;
  border-radius: 8px;
  color: #a99cff;
  background: rgba(121,92,255,.1);
}

.ai-status strong {
  display: block;
  font-size: 10px;
}

.ai-status div span {
  display: block;
  margin-top: 3px;
  color: var(--muted);
  font-size: 9px;
}

.bottom-actions {
  display: flex;
  gap: 7px;
}

.example-button,
.reset-button {
  min-height: 38px;
  padding: 0 12px;
  display: flex;
  align-items: center;
  gap: 6px;
  border: 1px solid var(--border);
  border-radius: 9px;
  color: var(--muted);
  background: transparent;
  font-size: 10px;
  font-weight: 600;
}

.convert-button {
  min-height: 40px;
  padding: 0 17px;
  display: flex;
  align-items: center;
  gap: 7px;
  border: 0;
  border-radius: 10px;
  color: white;
  background: linear-gradient(135deg,#785cff,#5e48d4);
  box-shadow: 0 8px 25px rgba(121,92,255,.24);
  font-size: 11px;
  font-weight: 700;
}

.spinner {
  width: 14px;
  height: 14px;
  border: 2px solid rgba(255,255,255,.3);
  border-top-color: white;
  border-radius: 50%;
  animation: spin .7s linear infinite;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}

.result-bar {
  padding: 10px 20px;
  display: flex;
  justify-content: space-between;
  border-top: 1px solid rgba(54,211,153,.1);
  color: var(--muted);
  font-size: 10px;
}

.result-bar > div {
  display: flex;
  align-items: center;
  gap: 8px;
}

.result-bar button {
  border: 0;
  color: var(--success);
  background: transparent;
  font-size: 10px;
  font-weight: 700;
}

.history-section {
  padding-bottom: 80px;
}

.section-heading {
  margin-bottom: 17px;
  display: flex;
  align-items: end;
  justify-content: space-between;
}

.eyebrow {
  color: #9b87ff;
  font-size: 9px;
  font-weight: 800;
  letter-spacing: .12em;
}

.section-heading h2 {
  margin: 5px 0 0;
  font-size: 20px;
}

.clear-history {
  padding: 7px 10px;
  display: flex;
  align-items: center;
  gap: 6px;
  border: 0;
  border-radius: 8px;
  color: var(--muted);
  background: transparent;
  font-size: 10px;
}

.empty-history {
  min-height: 110px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-direction: column;
  gap: 8px;
  border: 1px dashed var(--border);
  border-radius: 16px;
  color: var(--muted);
}

.empty-history p {
  margin: 0;
  font-size: 11px;
}

.history-list {
  display: grid;
  grid-template-columns: repeat(2,minmax(0,1fr));
  gap: 9px;
}

.history-item {
  position: relative;
  padding: 14px;
  border: 1px solid var(--border);
  border-radius: 13px;
  background: rgba(255,255,255,.018);
}

.history-direction {
  display: flex;
  align-items: center;
  gap: 5px;
  color: #9b87ff;
  font-size: 9px;
  font-weight: 700;
  text-transform: uppercase;
}

.history-item p {
  margin: 9px 0 18px;
  color: var(--muted);
  font-family: "Noto Naskh Arabic",Inter,sans-serif;
  font-size: 13px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.history-item time {
  position: absolute;
  right: 14px;
  bottom: 14px;
  color: var(--muted);
  font-size: 8px;
}

.footer {
  border-top: 1px solid var(--border);
}

.footer-inner {
  min-height: 76px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.footer strong {
  display: block;
  font-size: 11px;
}

.footer span {
  display: block;
  margin-top: 3px;
  color: var(--muted);
  font-size: 9px;
}

.footer-right {
  color: var(--muted);
  font-size: 9px;
}

@media (max-width: 850px) {
  .conversion-grid {
    grid-template-columns: 1fr;
  }

  .conversion-middle {
    height: 25px;
  }

  .conversion-arrow {
    transform: rotate(90deg);
  }

  .text-panel textarea {
    height: 240px;
  }

  .converter-bottom {
    align-items: stretch;
    flex-direction: column;
    gap: 14px;
  }

  .bottom-actions {
    justify-content: flex-end;
  }

  .history-list {
    grid-template-columns: 1fr;
  }
}

@media (max-width: 600px) {
  .header-inner,
  main,
  .footer-inner {
    width: calc(100% - 24px);
  }

  .github-link span {
    display: none;
  }

  .github-link {
    width: 38px;
    padding: 0;
    justify-content: center;
  }

  .hero {
    padding: 58px 0 32px;
  }

  .hero h1 {
    font-size: 42px;
  }

  .converter-toolbar {
    align-items: stretch;
    flex-direction: column;
    gap: 9px;
  }

  .direction-switcher {
    width: 100%;
  }

  .direction-button {
    flex: 1;
    justify-content: center;
  }

  .swap-button {
    justify-content: center;
  }

  .conversion-grid {
    padding: 12px;
  }

  .converter-bottom {
    padding: 13px;
  }

  .bottom-actions {
    display: grid;
    grid-template-columns: 1fr 1fr;
  }

  .convert-button {
    grid-column: 1 / -1;
  }

  .example-button,
  .reset-button {
    justify-content: center;
  }

  .footer-inner {
    align-items: flex-start;
    flex-direction: column;
    justify-content: center;
    gap: 8px;
  }
}
'@

Write-File "README.md" @'
# UniInPage

Frontend-only interface for an AI-powered Unicode ↔ InPage text conversion tool.

## Features

- Unicode → InPage
- InPage → Unicode
- Responsive design
- Dark/light mode
- Urdu-friendly editor
- Character and word counters
- Copy output
- Download text
- Clear controls
- Conversion history
- Example text
- Loading state
- React + Vite

## Installation

```bash
npm install