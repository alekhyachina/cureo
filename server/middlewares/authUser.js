const jwt = require('jsonwebtoken');

const auth = async (req, res, next) => {
    try{
        const token = req.header("x-auth-token");
        if(!token)
            return res.status(401).json({msg: "No auth token, access denied."});
            
        const verified = jwt.verify(token, process.env.JWT_SECRET);
        if(!verified) return res.status(401).json({msg: "Token verification failed, authorization denied."});
        req.user = verified.id;
        req.token = token;
        next();
        
        }catch(err){
        // 401, not 500 — see the identical note in authPy.js. Note req.user is
        // deliberately left as `verified.id` (a bare string): eight call sites
        // in user.routes.js consume it that way, including
        // User.findById(req.user) on GET /, so normalising it to an object
        // here would break every client's startup.
        return res.status(401).json({msg: 'Invalid or expired token, authorization denied.'});
    }
};

module.exports = auth;