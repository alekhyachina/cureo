const jwt = require('jsonwebtoken');

const authLung = (req, res, next) => {
  const token = req.header('x-auth-token');
  if (!token) {
    return res.status(401).json({ error: 'Unauthorized access, token missing' });
  }

  try {
    const verified = jwt.verify(token, process.env.JWT_SECRET);
    if (!verified) {
      return res.status(401).json({ msg: "Token verification failed, authorization denied." });
    }

    
    req.user = verified; 
    next();
  } catch (error) {
    // 401, not 500: an invalid, malformed or expired token is the
    // caller's problem, not a server fault. The old form also echoed
    // jwt's raw message ('invalid signature', 'jwt malformed', and
    // 'secretOrPrivateKey must have a value' — which confirms an unset
    // JWT_SECRET) straight back to the client.
    return res.status(401).json({ msg: 'Invalid or expired token, authorization denied.' });
  }
};

module.exports = authLung;
