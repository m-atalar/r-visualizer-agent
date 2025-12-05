import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App.jsx'
import './index.css'

console.log("Main.jsx is executing...");

try {
  const root = ReactDOM.createRoot(document.getElementById('root'));
  console.log("Root created, rendering App...");
  root.render(
    <React.StrictMode>
      <App />
    </React.StrictMode>,
  )
  console.log("App rendered.");
} catch (error) {
  console.error("Error in main.jsx:", error);
}
