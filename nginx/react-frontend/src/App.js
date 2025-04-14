import React, { Component } from 'react';
import logo from './logo.svg';
import './App.css';

class App extends Component {
  render() {
    return (
      <div className="App">
        <div className="App-header">
          <img src={logo} className="App-logo" alt="logo" />
          <h2>Welcome to Sample React , Nginx , Keycloak Oauth2 IAM App</h2>
        </div>
        <p className="App-intro">
          Go to <a href="/register">Register</a> page to create a new user in Keycloak IAM
        </p>
      </div>
    );
  }
}

export default App;
