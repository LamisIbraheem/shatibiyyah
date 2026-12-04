# تسميع متن الشاطبية

صفحة ويب لتسميع متن الشاطبية (حرز الأماني ووجه التهاني) بالميكروفون: تُعرض صفحات المتن المصوّرة، وتتلوّن الكلمات أثناء القراءة — الأخضر صحيح، والأحمر خطأ، والبرتقالي ساقط.

A web page for reciting the Shatibiyyah from memory with the microphone. The scanned pages are shown and each word is coloured as it is recited: green correct, red wrong, orange skipped.

## How it works

- Everything runs in the visitor's browser. There is no server to keep running: the site is static files.
- Speech-to-text is the browser's own (Web Speech API). It works in **Google Chrome**, **Microsoft Edge** and **Safari**; not in Firefox or Brave.
- The microphone needs `https://` (GitHub Pages provides it) or `http://localhost`.
- Progress (colours, position) is saved in each visitor's own browser.

## Files

| File | What it is |
| --- | --- |
| `index.html` | The whole app |
| `matn.txt` | The text of the matn (1173 verses), used to check the recitation |
| `pages/` | The scanned pages of the printed edition |
| `layout.json` | Where each verse and hemistich sits on the scanned pages |
| `serve.ps1`, `start.cmd` | Run it locally on Windows: double-click `start.cmd` |
