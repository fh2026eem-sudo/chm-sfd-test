'use strict';

const { handler } = require('../server');

module.exports = (req, res) => {
  req.url = '/health';
  return handler(req, res);
};
