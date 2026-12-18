require('dotenv').config();

const express = require('express');
const path = require('path');

const app = express();
const port = Number(process.env.PORT) || 3000;

app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(express.urlencoded({ extended: false }));
app.use(express.static(path.join(__dirname, 'public')));
app.use((req, res, next) => {
  res.locals.currentPath = req.path;
  next();
});

app.get('/', (req, res) => res.send('Việc Gần - Express/EJS starter is ready.'));
app.get('/health', (req, res) => res.json({ status: 'ok', app: 'viec-gan', mode: 'starter' }));
app.use((req, res) => res.status(404).send('Không tìm thấy trang.'));

app.use((error, req, res, next) => {
  console.error(error);
  res.status(500).send('Lỗi hệ thống.');
});

if (require.main === module) {
  app.listen(port, () => console.log(`Việc Gần đang chạy tại http://localhost:${port}`));
}

module.exports = app;
