import React from 'react';
import { Routes, Route, Link } from 'react-router-dom'; // 추가
import './App.css';
import Login from './login'; // 이전에 만든 Login 컴포넌트

function App() {
  return (
    <div className="App">
      {/* 1. 기존 <a> 태그를 <Link>로 수정 */}
      <header className="App-header">
        <Link 
          className="App-link" 
          to="/login" // 이동할 경로 설정
        >
          Learn React test (로그인 페이지로 이동)
        </Link>
      </header>

      {/* 2. 경로(URL)에 따라 보여줄 컴포넌트 정의 */}
      <Routes>
        {/* 기본 경로(/)일 때 보여줄 내용이 있다면 추가 가능 */}
        <Route path="/login" element={<Login />} />
      </Routes>
    </div>
  );
}

export default App;