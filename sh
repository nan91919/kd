<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>벽돌 깨기 게임</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            padding: 20px;
        }

        .game-container {
            text-align: center;
        }

        h1 {
            color: white;
            margin-bottom: 20px;
            font-size: 2.5em;
            text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.3);
        }

        .game-info {
            display: flex;
            justify-content: center;
            gap: 40px;
            margin-bottom: 20px;
            color: white;
            font-size: 1.2em;
            font-weight: bold;
        }

        .game-info div {
            background: rgba(0, 0, 0, 0.3);
            padding: 10px 20px;
            border-radius: 10px;
        }

        canvas {
            display: block;
            border: 3px solid white;
            background: #1a1a2e;
            border-radius: 10px;
            cursor: none;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.3);
        }

        .controls {
            color: white;
            margin-top: 20px;
            font-size: 1.1em;
        }

        button {
            margin-top: 15px;
            padding: 12px 30px;
            font-size: 1.1em;
            background: white;
            color: #667eea;
            border: none;
            border-radius: 25px;
            cursor: pointer;
            font-weight: bold;
            transition: transform 0.2s, box-shadow 0.2s;
        }

        button:hover {
            transform: scale(1.05);
            box-shadow: 0 5px 20px rgba(0, 0, 0, 0.3);
        }

        .game-over {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: white;
            padding: 40px;
            border-radius: 20px;
            text-align: center;
            z-index: 1000;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
            display: none;
            min-width: 300px;
        }

        .game-over h2 {
            color: #667eea;
            margin-bottom: 20px;
            font-size: 2em;
        }

        .game-over p {
            color: #333;
            font-size: 1.2em;
            margin-bottom: 10px;
        }

        .game-over button {
            margin: 15px 10px;
        }

        .overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            display: none;
            z-index: 999;
        }

        .overlay.active {
            display: block;
        }

        .game-over.active {
            display: block;
        }

        @media (max-width: 600px) {
            h1 {
                font-size: 1.8em;
            }

            .game-info {
                gap: 20px;
                font-size: 1em;
            }

            .game-info div {
                padding: 8px 15px;
            }

            canvas {
                max-width: 100%;
                height: auto;
            }
        }
    </style>
</head>
<body>
    <div class="game-container">
        <h1>🧱 벽돌 깨기</h1>
        
        <div class="game-info">
            <div>점수: <span id="score">0</span></div>
            <div>레벨: <span id="level">1</span></div>
            <div>남은 벽돌: <span id="bricks">0</span></div>
        </div>

        <canvas id="gameCanvas"></canvas>

        <div class="controls">
            <p>🖱️ 마우스로 패들을 움직이세요 | 스페이스바로 게임 시작/일시정지</p>
        </div>

        <button onclick="togglePause()">일시정지/재개</button>
        <button onclick="resetGame()">새 게임</button>
    </div>

    <div class="overlay" id="overlay"></div>
    <div class="game-over" id="gameOverModal">
        <h2 id="gameOverTitle">게임 오버!</h2>
        <p id="gameOverScore">점수: 0</p>
        <p id="gameOverLevel">레벨: 1</p>
        <button onclick="resetGame()">다시 시작</button>
    </div>

    <script>
        const canvas = document.getElementById('gameCanvas');
        const ctx = canvas.getContext('2d');

        // 캔버스 크기 설정
        canvas.width = 800;
        canvas.height = 600;

        // 게임 변수
        let score = 0;
        let level = 1;
        let isPaused = false;
        let isGameOver = false;

        // 패들
        const paddle = {
            x: canvas.width / 2 - 50,
            y: canvas.height - 20,
            width: 100,
            height: 15,
            speed: 7,
            dx: 0
        };

        // 공
        let ball = {
            x: canvas.width / 2,
            y: canvas.height - 50,
            radius: 8,
            dx: 0,
            dy: 0,
            speed: 4
        };

        // 벽돌
        let bricks = [];
        const brickWidth = 75;
        const brickHeight = 15;
        const brickPadding = 10;
        const brickOffsetTop = 30;
        const brickOffsetLeft = 10;

        // 키보드 입력
        const keys = {};
        window.addEventListener('keydown', (e) => {
            keys[e.key] = true;
            if (e.key === ' ') {
                e.preventDefault();
                togglePause();
            }
        });

        window.addEventListener('keyup', (e) => {
            keys[e.key] = false;
        });

        // 마우스 움직임
        canvas.addEventListener('mousemove', (e) => {
            const rect = canvas.getBoundingClientRect();
            const mouseX = e.clientX - rect.left;
            paddle.x = mouseX - paddle.width / 2;

            // 패들이 캔버스를 벗어나지 않도록
            if (paddle.x < 0) paddle.x = 0;
            if (paddle.x + paddle.width > canvas.width) {
                paddle.x = canvas.width - paddle.width;
            }
        });

        function createBricks() {
            bricks = [];
            const cols = 9;
            const rows = 3 + Math.floor(level / 2);

            for (let row = 0; row < rows; row++) {
                for (let col = 0; col < cols; col++) {
                    const x = col * (brickWidth + brickPadding) + brickOffsetLeft;
                    const y = row * (brickHeight + brickPadding) + brickOffsetTop;
                    bricks.push({
                        x: x,
                        y: y,
                        width: brickWidth,
                        height: brickHeight,
                        status: 1,
                        color: `hsl(${Math.random() * 60 + 200}, 100%, 50%)`
                    });
                }
            }
            document.getElementById('bricks').textContent = bricks.length;
        }

        function initGame() {
            createBricks();
            ball.x = canvas.width / 2;
            ball.y = canvas.height - 50;
            ball.dx = (Math.random() - 0.5) * ball.speed;
            ball.dy = -ball.speed;
            paddle.x = canvas.width / 2 - paddle.width / 2;
            isPaused = true;
            isGameOver = false;
        }

        function togglePause() {
            isPaused = !isPaused;
        }

        function resetGame() {
            score = 0;
            level = 1;
            document.getElementById('score').textContent = score;
            document.getElementById('level').textContent = level;
            document.getElementById('gameOverModal').classList.remove('active');
            document.getElementById('overlay').classList.remove('active');
            initGame();
        }

        function update() {
            if (isPaused || isGameOver) return;

            // 공 움직임
            ball.x += ball.dx;
            ball.y += ball.dy;

            // 공이 벽에 튕김 (좌우)
            if (ball.x - ball.radius < 0 || ball.x + ball.radius > canvas.width) {
                ball.dx = -ball.dx;
                ball.x = Math.max(ball.radius, Math.min(canvas.width - ball.radius, ball.x));
            }

            // 공이 천장에 튕김
            if (ball.y - ball.radius < 0) {
                ball.dy = -ball.dy;
            }

            // 공이 바닥에 떨어짐 (게임 오버)
            if (ball.y - ball.radius > canvas.height) {
                endGame();
                return;
            }

            // 공과 패들 충돌
            if (
                ball.y + ball.radius > paddle.y &&
                ball.y - ball.radius < paddle.y + paddle.height &&
                ball.x > paddle.x &&
                ball.x < paddle.x + paddle.width
            ) {
                ball.dy = -ball.dy;
                
                // 패들의 어느 부분에 맞았는지에 따라 각도 조정
                const hitPos = (ball.x - paddle.x) / paddle.width;
                ball.dx = (hitPos - 0.5) * ball.speed * 1.5;

                ball.y = paddle.y - ball.radius;
            }

            // 공과 벽돌 충돌
            for (let i = 0; i < bricks.length; i++) {
                const brick = bricks[i];
                if (brick.status === 0) continue;

                if (
                    ball.x > brick.x &&
                    ball.x < brick.x + brick.width &&
                    ball.y > brick.y &&
                    ball.y < brick.y + brick.height
                ) {
                    brick.status = 0;
                    score += 10 * level;
                    document.getElementById('score').textContent = score;

                    // 수평 또는 수직 충돌 판정
                    const overlapLeft = ball.x - (brick.x + brick.width);
                    const overlapRight = brick.x - (ball.x + ball.radius);
                    const overlapTop = ball.y - (brick.y + brick.height);
                    const overlapBottom = brick.y - (ball.y + ball.radius);

                    const minOverlapHorizontal = Math.min(Math.abs(overlapLeft), Math.abs(overlapRight));
                    const minOverlapVertical = Math.min(Math.abs(overlapTop), Math.abs(overlapBottom));

                    if (minOverlapHorizontal < minOverlapVertical) {
                        ball.dx = -ball.dx;
                    } else {
                        ball.dy = -ball.dy;
                    }

                    // 남은 벽돌 개수 확인
                    const remainingBricks = bricks.filter(b => b.status === 1).length;
                    document.getElementById('bricks').textContent = remainingBricks;

                    if (remainingBricks === 0) {
                        levelUp();
                    }
                    break;
                }
            }
        }

        function levelUp() {
            level++;
            document.getElementById('level').textContent = level;
            
            // 공의 속도 증가
            const speedIncrease = 1 + level * 0.1;
            ball.speed = Math.min(7, 4 * speedIncrease);
            ball.dx = (Math.random() - 0.5) * ball.speed;
            ball.dy = -ball.speed;

            ball.x = canvas.width / 2;
            ball.y = canvas.height - 50;
            paddle.x = canvas.width / 2 - paddle.width / 2;
            isPaused = true;

            createBricks();
        }

        function endGame() {
            isGameOver = true;
            document.getElementById('gameOverTitle').textContent = 
                level > 1 ? '👏 완료!' : '게임 오버!';
            document.getElementById('gameOverScore').textContent = `최종 점수: ${score}`;
            document.getElementById('gameOverLevel').textContent = `도달한 레벨: ${level}`;
            document.getElementById('gameOverModal').classList.add('active');
            document.getElementById('overlay').classList.add('active');
        }

        function draw() {
            // 캔버스 초기화
            ctx.fillStyle = '#1a1a2e';
            ctx.fillRect(0, 0, canvas.width, canvas.height);

            // 벽돌 그리기
            for (let brick of bricks) {
                if (brick.status === 1) {
                    ctx.fillStyle = brick.color;
                    ctx.fillRect(brick.x, brick.y, brick.width, brick.height);
                    ctx.strokeStyle = 'rgba(255, 255, 255, 0.3)';
                    ctx.lineWidth = 1;
                    ctx.strokeRect(brick.x, brick.y, brick.width, brick.height);
                }
            }

            // 패들 그리기
            ctx.fillStyle = '#00ff88';
            ctx.shadowColor = 'rgba(0, 255, 136, 0.5)';
            ctx.shadowBlur = 10;
            ctx.fillRect(paddle.x, paddle.y, paddle.width, paddle.height);
            ctx.shadowColor = 'transparent';

            // 공 그리기
            ctx.fillStyle = '#ff6b6b';
            ctx.shadowColor = 'rgba(255, 107, 107, 0.5)';
            ctx.shadowBlur = 10;
            ctx.beginPath();
            ctx.arc(ball.x, ball.y, ball.radius, 0, Math.PI * 2);
            ctx.fill();
            ctx.shadowColor = 'transparent';

            // 일시정지 표시
            if (isPaused && !isGameOver) {
                ctx.fillStyle = 'rgba(0, 0, 0, 0.5)';
                ctx.fillRect(0, 0, canvas.width, canvas.height);
                ctx.fillStyle = 'white';
                ctx.font = 'bold 30px Arial';
                ctx.textAlign = 'center';
                ctx.fillText('스페이스바를 눌러 시작하세요', canvas.width / 2, canvas.height / 2);
            }
        }

        function gameLoop() {
            update();
            draw();
            requestAnimationFrame(gameLoop);
        }

        // 게임 시작
        initGame();
        gameLoop();
    </script>
</body>
</html>
