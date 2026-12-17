/* eslint-disable no-unused-vars */
import express from 'express';
import bodyParser from 'body-parser';
import path from 'path';
import responseheader from './services/responseheader.js';
import datetime from './services/datetime.js';
import helpers from './services/helpers.js';

const app = express();
const port = 5000;
const thedate = datetime.getDateTime();
let db = null;
const version = 'server.js:1.03, Dec 11 2026 ';

//---------------------------------------------------------------------------------------------------------
// Install middleware responsible for response header settings
//---------------------------------------------------------------------------------------------------------
app.use(responseheader);
app.use(bodyParser.json());

app.get('/', (req, res) => {
  let serverpath = path.resolve('./');
  // Check if the resolved path ends with 'server' and if so, get its parent directory  
  // This is to ensure that the server can serve the client files correctly regardless of whether 
  // it's run from the 'server' directory or its parent directory  
  if(serverpath.endsWith('server')) {
    serverpath = path.dirname(serverpath);
  }
  // Server static files from the client/dist directory and serve index.html for the root path
  app.use(express.static(path.join(serverpath, '/dist')));
  res.sendFile(path.join(serverpath, '/dist/index.html'));
});
// -----------------------------------
app.get('/api/tech/env', async (req, res) => {
  try {
    const serverenv = await helpers.findEnvFile();  
    console.log(`Server environment variables: ${JSON.stringify(serverenv)}`);
    res.json({status: 'success',  serverenv });
  } 
  catch (error) {
    console.error('Error fetching environment variables:', error);
    res.json({ status: 'error', message: 'Cannot locate environment file' });
  }
}); 


app.listen(port, () => {
  console.log(`Server is running on http://localhost:${port}`);
  console.log(`${version}`);
}); 
