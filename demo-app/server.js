const express = require('express');
const sanitizeHtml = require('sanitize-html');

const app = express();
const port = 3000;

app.use(express.urlencoded({ extended: false }));

function renderPage(input, output) {
  return `<!doctype html>
<html lang="de">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>sanitize-html Demo</title>
    <style>
      body { font-family: sans-serif; max-width: 800px; margin: 2rem auto; line-height: 1.4; }
      textarea { width: 100%; min-height: 120px; }
      .box { padding: 1rem; border: 1px solid #ddd; border-radius: 8px; background: #fafafa; margin-top: 1rem; }
      .hint { color: #666; font-size: 0.95rem; }
      code { background: #eee; padding: 0.1rem 0.3rem; border-radius: 4px; }
    </style>
  </head>
  <body>
    <h1>sanitize-html Demo</h1>
    <p>Diese Demo zeigt den Unterschied zwischen einer verwundbaren und einer gefixten Version.</p>
    <p class="hint">Harmloser PoC-String fuer die lokale Demo: <code>&lt;img src=x onerror=alert('demo')&gt;</code></p>
    <form method="post" action="/preview">
      <label for="content">Kommentar / HTML:</label><br />
      <textarea id="content" name="content">${input || ''}</textarea><br />
      <button type="submit">Sanitizen und rendern</button>
    </form>
    <div class="box">
      <strong>Sanitized Output (wird absichtlich als HTML gerendert):</strong>
      <div>${output || '<em>Noch keine Ausgabe</em>'}</div>
    </div>
  </body>
</html>`;
}

app.get('/', (_req, res) => {
  res.send(renderPage('', ''));
});

app.post('/preview', (req, res) => {
  const userInput = req.body.content || '';
  const sanitized = sanitizeHtml(userInput);
  res.send(renderPage(userInput, sanitized));
});

app.listen(port, () => {
  console.log(`Demo app listening on http://localhost:${port}`);
});
