index.html
  <!DOCTYPE html>
<html>
<head>
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Khan Casino</title>
<style>
body{
  margin:0;
  font-family:Arial;
  background:#0f3b2e;
  color:white;
  text-align:center;
}
header{
  background:black;
  padding:15px;
  font-size:24px;
  font-weight:bold;
}
.container{
  padding:20px;
}
input{
  padding:10px;
  border-radius:8px;
  border:none;
}
button{
  padding:10px 20px;
  border:none;
  border-radius:8px;
  background:gold;
  font-weight:bold;
  cursor:pointer;
  margin:5px;
}
.slot{
  font-size:60px;
  margin:10px;
}
.history{
  background:#111;
  padding:10px;
  margin-top:20px;
  max-height:150px;
  overflow:auto;
}
</style>
</head>
<body>

<header>🎰 KHAN CASINO</header>

<div class="container" id="loginArea">
  <h2>Login</h2>
  <input type="text" id="username" placeholder="Enter Name">
  <br><br>
  <button onclick="login()">Enter Casino</button>
</div>

<div class="container" id="gameArea" style="display:none;">
  <h3>Welcome, <span id="user"></span></h3>
  <h3>Balance: <span id="balance"></span> Coins</h3>
  <button onclick="addCoins()">Recharge +500</button>

  <div>
    <div class="slot" id="s1">🍒</div>
    <div class="slot" id="s2">🍋</div>
    <div class="slot" id="s3">🍉</div>
  </div>

  <button onclick="spin()">SPIN (100)</button>
  <h3 id="result"></h3>

  <div class="history">
    <h4>Game History</h4>
    <div id="history"></div>
  </div>
</div>

<script>
let symbols=["🍒","🍋","🍉","7️⃣","⭐"];
let balance=0;
let username="";

function login(){
  username=document.getElementById("username").value;
  if(username=="") return;

  localStorage.setItem("user",username);
  balance=localStorage.getItem("balance_"+username);
  if(balance==null){
    balance=1000;
  }

  startGame();
}

function startGame(){
  document.getElementById("loginArea").style.display="none";
  document.getElementById("gameArea").style.display="block";
  document.getElementById("user").innerHTML=username;
  document.getElementById("balance").innerHTML=balance;
  loadHistory();
}

function addCoins(){
  balance=parseInt(balance)+500;
  saveData("Recharge +500");
}

function spin(){
  if(balance<100){
    document.getElementById("result").innerHTML="No Balance!";
    return;
  }

  balance-=100;

  let r1=symbols[Math.floor(Math.random()*symbols.length)];
  let r2=symbols[Math.floor(Math.random()*symbols.length)];
  let r3=symbols[Math.floor(Math.random()*symbols.length)];

  document.getElementById("s1").innerHTML=r1;
  document.getElementById("s2").innerHTML=r2;
  document.getElementById("s3").innerHTML=r3;

  if(r1==r2 && r2==r3){
    balance+=700;
    document.getElementById("result").innerHTML="🎉 Jackpot +700!";
    saveData("Jackpot +700");
  }else{
    document.getElementById("result").innerHTML="Try Again";
    saveData("Lost -100");
  }
}

function saveData(action){
  localStorage.setItem("balance_"+username,balance);
  document.getElementById("balance").innerHTML=balance;

  let history=localStorage.getItem("history_"+username);
  if(history==null) history="";
  history=action+"<br>"+history;
  localStorage.setItem("history_"+username,history);
  loadHistory();
}

function loadHistory(){
  let history=localStorage.getItem("history_"+username);
  if(history==null) history="";
  document.getElementById("history").innerHTML=history;
}
</script>

</body>
</html>
