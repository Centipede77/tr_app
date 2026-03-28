const express = require('express');
const jsonServer = require('json-server');
const bodyParser = require('body-parser');
const cors = require('cors');
const jwt = require('jsonwebtoken');
const fs = require('fs');
const path = require('path');

const app = express();
const router = jsonServer.router(path.join(__dirname, 'db.json'));
const middlewares = jsonServer.defaults();

const SECRET = 'finance-tracker-secret';
const PORT = 3000;

app.use(cors());
app.use(bodyParser.json());
app.use(middlewares);

function readDb() {
  return JSON.parse(fs.readFileSync(path.join(__dirname, 'db.json'), 'utf-8'));
}

function writeDb(data) {
  fs.writeFileSync(path.join(__dirname, 'db.json'), JSON.stringify(data, null, 2));
}

function createToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email,
      name: user.name,
    },
    SECRET,
    { expiresIn: '7d' }
  );
}

function authMiddleware(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : null;

  if (!token) {
    return res.status(401).json({ message: 'Missing token' });
  }

  try {
    const payload = jwt.verify(token, SECRET);
    req.user = payload;
    next();
  } catch (error) {
    return res.status(401).json({ message: 'Invalid token' });
  }
}

app.post('/auth/register', (req, res) => {
  const { name, email, password } = req.body || {};
  const db = readDb();

  if (!name || !email || !password) {
    return res.status(400).json({ message: 'name, email and password are required' });
  }

  const exists = db.users.find((u) => u.email.toLowerCase() === String(email).toLowerCase());
  if (exists) {
    return res.status(409).json({ message: 'User already exists' });
  }

  const user = {
    id: `u${Date.now()}`,
    name,
    email,
    password,
  };

  db.users.push(user);
  writeDb(db);

  const accessToken = createToken(user);

  return res.status(201).json({
    accessToken,
    user: {
      id: user.id,
      name: user.name,
      email: user.email,
    },
  });
});

app.post('/auth/login', (req, res) => {
  const { email, password } = req.body || {};
  const db = readDb();

  const user = db.users.find(
    (u) => u.email.toLowerCase() === String(email).toLowerCase() && u.password === password
  );

  if (!user) {
    return res.status(401).json({ message: 'Invalid credentials' });
  }

  const accessToken = createToken(user);

  return res.json({
    accessToken,
    user: {
      id: user.id,
      name: user.name,
      email: user.email,
    },
  });
});

app.use('/transactions', authMiddleware);

app.get('/transactions', (req, res) => {
  const db = readDb();
  const list = db.transactions
    .filter((t) => t.userId === req.user.sub)
    .sort((a, b) => new Date(b.date) - new Date(a.date));
  res.json(list);
});

app.post('/transactions', (req, res) => {
  const db = readDb();
  const transaction = {
    ...req.body,
    id: req.body.id || `t${Date.now()}`,
    userId: req.user.sub,
  };

  db.transactions.push(transaction);
  writeDb(db);
  res.status(201).json(transaction);
});

app.put('/transactions/:id', (req, res) => {
  const db = readDb();
  const index = db.transactions.findIndex(
    (t) => t.id === req.params.id && t.userId === req.user.sub
  );

  if (index === -1) {
    return res.status(404).json({ message: 'Transaction not found' });
  }

  db.transactions[index] = {
    ...db.transactions[index],
    ...req.body,
    id: db.transactions[index].id,
    userId: req.user.sub,
  };

  writeDb(db);
  res.json(db.transactions[index]);
});

app.delete('/transactions/:id', (req, res) => {
  const db = readDb();
  const index = db.transactions.findIndex(
    (t) => t.id === req.params.id && t.userId === req.user.sub
  );

  if (index === -1) {
    return res.status(404).json({ message: 'Transaction not found' });
  }

  const removed = db.transactions.splice(index, 1)[0];
  writeDb(db);
  res.json(removed);
});

app.use(router);

app.listen(PORT, () => {
  console.log(`Finance Tracker API is running on http://localhost:${PORT}`);
});
