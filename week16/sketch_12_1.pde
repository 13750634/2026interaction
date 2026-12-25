PImage img1, img2, img3, img4, imgHole, imgT, imgX, imgM; // 新增 imgM: 第三關通關之門(m.png)
PImage[] bodyImages = new PImage[5];    // 存放 5 張身體圖片
PFont myFont;

// 畫布分區設定：左側 500x500 遊戲區 + 右側 260x500 道具介紹表（第 3 關改為全螢幕 760x500）
int gameW = 500;          // 第 1、2 關遊戲區寬度固定為 500
int panelW = 260;         // 右側道具介紹表寬度 260

// 關卡與地洞相關變數
int level = 0;            // 0 = 關卡選擇畫面, 1 = 第1關, 2 = 第2關, 3 = 第3關(迷宮), 4 = 全破通關畫面
float xHole, yHole;       // 地洞座標
boolean showHole = false; // 場上是否已出現地洞

// 第二關推石頭任務相關變數（改用清單支援多顆石頭與多個紅叉）
ArrayList<PVector> stones = new ArrayList<PVector>(); // 石頭 t 清單
ArrayList<PVector> marks = new ArrayList<PVector>();  // 紅叉 x 清單
int pushWave = 1;               // 目前波數（第 1 波 1 組、第 2 波 2 組、第 3 波 3 組）
int pushCompleteCount = 0;      // 累積完成次數（石頭推到紅叉的總數）
int targetPushCount = 6;        // 目標完成組數（達 6 組後不再產生）

// 第三關迷宮設定（19x13，每格約 40x38.5，鋪滿 760x500 全螢幕）
int mazeCols = 19;
int mazeRows = 13;
float cellW, cellH;
int[][] mazeMap = {
  {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
  {1,0,0,0,1,0,0,0,0,0,1,0,0,0,0,0,0,0,1},
  {1,0,1,0,1,0,1,1,1,0,1,0,1,1,1,1,1,0,1},
  {1,0,1,0,0,0,1,0,0,0,0,0,1,0,0,0,1,0,1},
  {1,0,1,1,1,1,1,0,1,1,1,0,1,0,1,0,1,0,1},
  {1,0,0,0,0,0,0,0,1,0,0,0,0,0,1,0,0,0,1},
  {1,1,1,1,1,0,1,1,1,0,1,1,1,1,1,1,1,0,1},
  {1,0,0,0,1,0,0,0,0,0,1,0,0,0,0,0,1,0,1},
  {1,0,1,0,1,1,1,1,1,0,1,0,1,1,1,0,1,0,1},
  {1,0,1,0,0,0,0,0,1,0,0,0,1,0,0,0,0,0,1},
  {1,0,1,1,1,0,1,0,1,1,1,0,1,0,1,1,1,0,1},
  {1,0,0,0,0,0,1,0,0,0,0,0,0,0,1,0,0,0,1},
  {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
};
float doorX, doorY;       // 第三關通關門 m.png 座標
int targetMazeLen = 10;   // 開啟通關門所需的蛇身長度

// 玩家（蛇頭）相關變數
float x, y;               // 玩家中心座標
float vx = 0, vy = 0;     // 玩家移動速度向量
float baseSpeed = 4;      // 原本的基礎速度
float boostSpeed = 5;     // 加速後的速度
float speed = baseSpeed;  // 目前移動速度
int speedEndTime = 0;     // 加速效果結束的時間點（毫秒）
boolean isSpeedBoosted = false; // 目前是否處於加速狀態
float dirX = 1, dirY = 0; // 最後面對的方向
float playerSize = 50;    // 玩家圖片大小（第1、2關 50x50；第3關 25x25）

// 貪食蛇身體跟隨相關變數
int bodyLength = 0;       // 目前增加的身體節數（總長度 = bodyLength + 1）
float bodySpacing = 48;   // 每節身體之間的固定像素距離（第3關縮小為 22）
ArrayList<PVector> pathHistory = new ArrayList<PVector>(); // 記錄玩家移動軌跡

// 炸彈道具變數（僅第一關使用）
float x2, y2;             // 地上炸彈座標
int bombCount = 0;        // 手上炸彈數
boolean showBomb = true;  // 地上是否有炸彈

// 變長道具變數（第一、二、三關使用）
float x3, y3;             // 變長道具座標

// 加速道具變數（第一、二關使用）
float x4, y4;             // 加速道具座標

// 飛行中的炸彈清單
ArrayList<float[]> flyingBombs = new ArrayList<float[]>();
float bombSpeed = 8;
float blastWidth = 100;   // 炸彈炸出的缺口寬度 100

// 牆壁清單：每段記錄 {中心X, 中心Y, 寬度W, 高度H, wallID}
ArrayList<float[]> walls = new ArrayList<float[]>();
int targetWalls = 5;      // 場上維持 5 堵主牆
int nextWallID = 1;       // 牆壁專屬編號
float wallLength = 100;   // 新牆壁長度 100
float wallThickness = 12; // 牆壁粗細 12 像素

void setup() {
  size(760, 500);
  cellW = width / float(mazeCols);
  cellH = height / float(mazeRows);
  
  myFont = createFont("Microsoft JhengHei", 24);
  textFont(myFont);
  
  // 1. 載入所有圖片
  img1 = loadImage("long.png");     // 玩家蛇頭 (PNG)
  img2 = loadImage("1.jpg");        // 炸彈 (JPG)
  img3 = loadImage("2.jpg");        // 變長蘋果 (JPG)
  img4 = loadImage("3.png");        // 加速火箭 (PNG)
  imgHole = loadImage("hole.jpg");  // 地洞 (JPG)
  imgT = loadImage("t.png");        // 石頭 (PNG)
  imgX = loadImage("x.png");        // 目標點 (PNG)
  imgM = loadImage("m.png");        // 第三關通關之門 (PNG)
  
  // 2. 設定身體節數使用的 5 張圖片
  bodyImages[0] = img1;                       // long.png
  bodyImages[1] = loadImage("long2.png");     // PNG
  bodyImages[2] = loadImage("long3.jpg");     // JPG
  bodyImages[3] = loadImage("long4.jpg");     // JPG
  bodyImages[4] = loadImage("long5.jpg");     // JPG
  
  x = gameW / 2;
  y = height / 2;
  pathHistory.add(new PVector(x, y));
}

void draw() {
  background(255);
  imageMode(CENTER);
  rectMode(CENTER);
  
  // ==========================================
  //              關卡選擇畫面 (level == 0)
  // ==========================================
  if (level == 0) {
    drawLevelSelectScreen();
    return;
  }
  
  // ==========================================
  //              全破通關畫面 (level == 4)
  // ==========================================
  if (level == 4) {
    drawVictoryScreen();
    return;
  }
  
  // --- 檢查 10 秒加速計時器是否到期（跨關卡依然有效） ---
  if (isSpeedBoosted && millis() >= speedEndTime) {
    isSpeedBoosted = false;
    speed = baseSpeed;
    if (vx != 0 || vy != 0) {
      vx = dirX * speed;
      vy = dirY * speed;
    }
  }
  
  int currentGap = max(1, round(bodySpacing / speed));
  
  // ==========================================
  //              第一關邏輯 (level == 1)
  // ==========================================
  if (level == 1) {
    fill(0);
    noStroke();
    for (int i = 0; i < walls.size(); i++) {
      float[] w = walls.get(i);
      rect(w[0], w[1], w[2], w[3]);
    }
    
    float nextX = x + vx;
    float nextY = y + vy;
    
    if (hitAnyWall(nextX, nextY, playerSize, playerSize)) {
      vx = 0;
      vy = 0;
    } else {
      if (vx != 0 || vy != 0) {
        x = nextX;
        y = nextY;
        pathHistory.add(0, new PVector(x, y));
        
        int maxHistory = (bodyLength + 2) * currentGap;
        while (pathHistory.size() > maxHistory) {
          pathHistory.remove(pathHistory.size() - 1);
        }
      }
    }
    
    if ((vx != 0 || vy != 0) && hitSelfBody(currentGap)) {
      bodyLength = 0;
      showHole = false;
      pathHistory.clear();
      pathHistory.add(new PVector(x, y));
    }
    
    if (x < 0 || x > gameW || y < 0 || y > height) {
      x = gameW / 2;
      y = height / 2;
      vx = 0;
      vy = 0;
      bodyLength = 0;
      showHole = false;
      isSpeedBoosted = false;
      speed = baseSpeed;
      pathHistory.clear();
      pathHistory.add(new PVector(x, y));
    }
    
    if (!showBomb && bombCount < 5) {
      spawnBomb();
      showBomb = true;
    }
    
    if (showBomb && dist(x, y, x2, y2) < 45) {
      bombCount++;
      if (bombCount < 5) {
        spawnBomb();
      } else {
        showBomb = false;
      }
    }
    
    if (dist(x, y, x3, y3) < 45) {
      bodyLength++;
      spawnFood();
      
      if ((bodyLength + 1) >= 10 && !showHole) {
        spawnHole();
        showHole = true;
      }
    }
    
    if (dist(x, y, x4, y4) < 45) {
      isSpeedBoosted = true;
      speed = boostSpeed;
      speedEndTime = millis() + 10000;
      if (vx != 0 || vy != 0) {
        vx = dirX * speed;
        vy = dirY * speed;
      }
      spawnSpeedItem();
    }
    
    if (showBomb) {
      image(img2, x2, y2, 50, 50);
    }
    image(img3, x3, y3, 50, 50);
    image(img4, x4, y4, 50, 50);
    
    if (showHole) {
      image(imgHole, xHole, yHole, 65, 65);
      if (dist(x, y, xHole, yHole) < 45) {
        enterLevel2();
      }
    }
    
    for (int i = flyingBombs.size() - 1; i >= 0; i--) {
      float[] b = flyingBombs.get(i);
      b[0] += b[2];
      b[1] += b[3];
      
      image(img2, b[0], b[1], 40, 40);
      
      int hitWallIndex = getHitWallIndex(b[0], b[1], 40, 40);
      if (hitWallIndex != -1) {
        explodeWall(hitWallIndex, b[0], b[1]);
        flyingBombs.remove(i);
      } else if (b[0] < 0 || b[0] > gameW || b[1] < 0 || b[1] > height) {
        flyingBombs.remove(i);
      }
    }
    
    drawSnakeBody(currentGap, 46);
    drawPlayerHead();
    
    fill(0);
    textAlign(LEFT, BASELINE);
    textSize(14);
    String speedText = isSpeedBoosted ? "加速(" + ceil((speedEndTime - millis()) / 1000.0) + "s)" : "正常";
    text("第1關 | 炸彈:" + bombCount + "/5 | 長度:" + (bodyLength + 1) + "/10 | 速度:" + speedText, 12, 28);
    if (showHole) {
      fill(200, 0, 0);
      text("地洞已出現！快進入通往第 2 關！", 12, 50);
    }
    
    drawItemGuidePanel();
  } 
  // ==========================================
  //              第二關邏輯 (level == 2)
  // ==========================================
  else if (level == 2) {
    if (vx != 0 || vy != 0) {
      x += vx;
      y += vy;
      pathHistory.add(0, new PVector(x, y));
      
      int maxHistory = (bodyLength + 2) * currentGap;
      while (pathHistory.size() > maxHistory) {
        pathHistory.remove(pathHistory.size() - 1);
      }
    }
    
    for (int i = stones.size() - 1; i >= 0; i--) {
      PVector s = stones.get(i);
      
      if (dist(x, y, s.x, s.y) < 42) {
        s.x += vx;
        s.y += vy;
        
        if (s.x <= 25 || s.x >= gameW - 25 || s.y <= 25 || s.y >= height - 25) {
          PVector newS = createValidStone();
          s.set(newS.x, newS.y);
          continue;
        }
      }
      
      for (int j = marks.size() - 1; j >= 0; j--) {
        PVector m = marks.get(j);
        if (dist(s.x, s.y, m.x, m.y) < 30) {
          stones.remove(i);
          marks.remove(j);
          pushCompleteCount++;
          break;
        }
      }
    }
    
    if (stones.isEmpty() && marks.isEmpty() && pushCompleteCount < targetPushCount) {
      pushWave++;
      spawnWave(pushWave);
    }
    
    if ((vx != 0 || vy != 0) && hitSelfBody(currentGap)) {
      resetLevel2OnDeath(false);
    }
    
    if (x < 0 || x > gameW || y < 0 || y > height) {
      resetLevel2OnDeath(true);
    }
    
    if (dist(x, y, x3, y3) < 45) {
      bodyLength++;
      spawnFood();
    }
    
    if (dist(x, y, x4, y4) < 45) {
      isSpeedBoosted = true;
      speed = boostSpeed;
      speedEndTime = millis() + 10000;
      if (vx != 0 || vy != 0) {
        vx = dirX * speed;
        vy = dirY * speed;
      }
      spawnSpeedItem();
    }
    
    if ((bodyLength + 1) >= 10 && pushCompleteCount >= targetPushCount && !showHole) {
      spawnHole();
      showHole = true;
    }
    
    for (PVector m : marks) {
      image(imgX, m.x, m.y, 50, 50);
    }
    image(img3, x3, y3, 50, 50);
    image(img4, x4, y4, 50, 50);
    for (PVector s : stones) {
      image(imgT, s.x, s.y, 50, 50);
    }
    
    if (showHole) {
      image(imgHole, xHole, yHole, 65, 65);
      if (dist(x, y, xHole, yHole) < 45) {
        enterLevel3();
      }
    }
    
    drawSnakeBody(currentGap, 46);
    drawPlayerHead();
    
    fill(0);
    textAlign(LEFT, BASELINE);
    textSize(14);
    String speedText = isSpeedBoosted ? "加速(" + ceil((speedEndTime - millis()) / 1000.0) + "s)" : "正常";
    text("第2關 | 長度:" + (bodyLength + 1) + "/10 | 完成:" + pushCompleteCount + "/" + targetPushCount + " | 速度:" + speedText, 12, 28);
    if (showHole) {
      fill(200, 0, 0);
      text("地洞已出現！快進入通往第 3 關！", 12, 50);
    }
    
    drawItemGuidePanel();
  }
  // ==========================================
  //         第三關邏輯：全螢幕複雜迷宮 (level == 3)
  //  （蛇頭 25x25、不可迴轉、吃到長度 10 才開啟通關門 m.png）
  // ==========================================
  else if (level == 3) {
    // 1. 繪製全螢幕迷宮牆壁
    rectMode(CORNER);
    noStroke();
    for (int r = 0; r < mazeRows; r++) {
      for (int c = 0; c < mazeCols; c++) {
        if (mazeMap[r][c] == 1) {
          fill(35, 42, 55);
          rect(c * cellW, r * cellH, cellW + 0.5, cellH + 0.5);
        } else {
          fill(248, 250, 252);
          rect(c * cellW, r * cellH, cellW + 0.5, cellH + 0.5);
        }
      }
    }
    rectMode(CENTER);
    
    // 2. 玩家移動與迷宮牆壁碰撞偵測（25x25）
    float nextX = x + vx;
    float nextY = y + vy;
    
    if (hitMazeWall(nextX, nextY, playerSize, playerSize)) {
      vx = 0;
      vy = 0;
    } else {
      if (vx != 0 || vy != 0) {
        x = nextX;
        y = nextY;
        pathHistory.add(0, new PVector(x, y));
        
        int maxHistory = (bodyLength + 2) * currentGap;
        while (pathHistory.size() > maxHistory) {
          pathHistory.remove(pathHistory.size() - 1);
        }
      }
    }
    
    // 3. 檢查是否吃到迷宮裡的變長蘋果
    if (dist(x, y, x3, y3) < 26) {
      bodyLength++;
      spawnFoodInMaze();
    }
    
    // 4. 繪製變長蘋果（配合通道大小顯示為 26x26）
    image(img3, x3, y3, 26, 26);
    
    // 5. 繪製通關之門 m.png（長度達 targetMazeLen 才開啟）
    boolean doorOpen = (bodyLength + 1) >= targetMazeLen;
    if (doorOpen) {
      image(imgM, doorX, doorY, 34, 34);
      noFill();
      stroke(40, 200, 90);
      strokeWeight(2.5);
      rect(doorX, doorY, 36, 36, 4);
      noStroke();
      
      // 玩家進入已開啟的門 -> 通關！
      if (dist(x, y, doorX, doorY) < 24) {
        level = 4;
      }
    } else {
      // 門尚未開啟（半透明 + 紅框鎖定提示）
      tint(255, 110);
      image(imgM, doorX, doorY, 34, 34);
      noTint();
      noFill();
      stroke(220, 60, 60);
      strokeWeight(2);
      rect(doorX, doorY, 36, 36, 4);
      noStroke();
    }
    
    // 6. 繪製蛇身與蛇頭（皆縮小為 25x25）
    drawSnakeBody(currentGap, 23);
    drawPlayerHead();
    
    // 7. 頂部精簡狀態列（半透明底，不擋迷宮）
    rectMode(CORNER);
    fill(0, 0, 0, 175);
    rect(0, 0, width, 30);
    
    fill(255);
    textAlign(LEFT, CENTER);
    textSize(14);
    String doorStatus = doorOpen ? "門已開啟！快前往右下角 m 門通關！" : "門已鎖定（需長度 " + targetMazeLen + " 才開啟）";
    text("第 3 關（迷宮） | 長度：" + (bodyLength + 1) + "/" + targetMazeLen + " | " + doorStatus, 14, 15);
    
    textAlign(RIGHT, CENTER);
    textSize(13);
    fill(210, 225, 255);
    text("不可迴轉 | 按 M 返回選單", width - 14, 15);
    rectMode(CENTER);
  }
}

// 判斷 25x25 的方塊是否撞到迷宮牆壁
boolean hitMazeWall(float cx, float cy, float cw, float ch) {
  float halfW = cw / 2.0 - 2; // 略微內縮 2px，讓過彎手感更滑順
  float halfH = ch / 2.0 - 2;
  
  float[] checkX = { cx - halfW, cx + halfW, cx - halfW, cx + halfW };
  float[] checkY = { cy - halfH, cy - halfH, cy + halfH, cy + halfH };
  
  for (int i = 0; i < 4; i++) {
    int c = floor(checkX[i] / cellW);
    int r = floor(checkY[i] / cellH);
    if (r < 0 || r >= mazeRows || c < 0 || c >= mazeCols) return true;
    if (mazeMap[r][c] == 1) return true;
  }
  return false;
}

// 在迷宮空地中隨機生成變長蘋果
void spawnFoodInMaze() {
  int attempts = 0;
  while (attempts < 300) {
    attempts++;
    int c = int(random(1, mazeCols - 1));
    int r = int(random(1, mazeRows - 1));
    if (mazeMap[r][c] == 0) {
      float fx = c * cellW + cellW / 2.0;
      float fy = r * cellH + cellH / 2.0;
      if (dist(fx, fy, x, y) > 45 && dist(fx, fy, doorX, doorY) > 40) {
        x3 = fx;
        y3 = fy;
        return;
      }
    }
  }
}

// 全破通關畫面 (level == 4)
void drawVictoryScreen() {
  rectMode(CORNER);
  fill(245, 250, 246);
  noStroke();
  rect(0, 0, width, height);
  
  imageMode(CENTER);
  if (imgM != null) image(imgM, width / 2.0, 140, 80, 80);
  
  fill(30, 150, 70);
  textAlign(CENTER, CENTER);
  textSize(38);
  text("恭喜全數通關！", width / 2.0, 230);
  
  fill(80);
  textSize(16);
  text("你已成功突破第 1、2 關與第 3 關複雜迷宮！", width / 2.0, 285);
  
  rectMode(CENTER);
  fill(70, 130, 220);
  rect(width / 2.0, 360, 220, 48, 12);
  fill(255);
  textSize(18);
  text("返回選單 (按 M)", width / 2.0, 360);
}

// 第二關死亡重置：所有計數歸零，但場上道具、石頭、紅叉不重生成
void resetLevel2OnDeath(boolean hitBoundary) {
  if (hitBoundary) {
    x = gameW / 2;
    y = height / 2;
    vx = 0;
    vy = 0;
  }
  bodyLength = 0;
  pushCompleteCount = 0;
  pushWave = 1;
  showHole = false;
  isSpeedBoosted = false;
  speed = baseSpeed;
  speedEndTime = 0;
  pathHistory.clear();
  pathHistory.add(new PVector(x, y));
}

// ==========================================
//          關卡選擇畫面繪製 (level == 0)
// ==========================================
void drawLevelSelectScreen() {
  rectMode(CORNER);
  fill(245, 247, 250);
  noStroke();
  rect(0, 0, width, height);
  
  imageMode(CENTER);
  if (img1 != null) {
    image(img1, width / 2.0, 95, 76, 76);
  }
  
  fill(30);
  textAlign(CENTER, CENTER);
  textSize(32);
  text("貪食蛇大冒險 - 選擇關卡", width / 2.0, 165);
  
  fill(110);
  textSize(15);
  text("請用滑鼠點擊下方按鈕，或按鍵盤數字鍵 1 / 2 / 3 開始遊戲", width / 2.0, 205);
  
  drawLevelCard(width / 2.0 - 210, 325, 180, 165, "第 1 關", "炸彈破牆挑戰", "長度達 10 開啟地洞", "按 1 開始", color(255, 100, 100));
  drawLevelCard(width / 2.0,       325, 180, 165, "第 2 關", "推石頭解謎",   "長度 10 + 推滿 6 組", "按 2 開始", color(70, 150, 240));
  drawLevelCard(width / 2.0 + 210, 325, 180, 165, "第 3 關", "全螢幕走迷宮", "長度 10 開啟 m 門",  "按 3 開始", color(80, 190, 120));
}

void drawLevelCard(float cx, float cy, float w, float h, String title, String sub, String goal, String hint, color accent) {
  boolean isHover = (mouseX > cx - w/2 && mouseX < cx + w/2 && mouseY > cy - h/2 && mouseY < cy + h/2);
  
  rectMode(CENTER);
  if (isHover) {
    fill(255);
    stroke(accent);
    strokeWeight(3);
  } else {
    fill(255);
    stroke(210);
    strokeWeight(1.5);
  }
  rect(cx, cy, w, h, 14);
  
  rectMode(CENTER);
  noStroke();
  fill(accent);
  rect(cx, cy - h/2 + 12, w - 2, 16, 12, 12, 0, 0);
  
  fill(30);
  textAlign(CENTER, CENTER);
  textSize(24);
  text(title, cx, cy - 32);
  
  fill(80);
  textSize(14);
  text(sub, cx, cy + 2);
  
  fill(120);
  textSize(12);
  text(goal, cx, cy + 28);
  
  fill(isHover ? accent : color(235, 238, 242));
  rect(cx, cy + 56, 100, 26, 13);
  fill(isHover ? 255 : 70);
  textSize(12);
  text(hint, cx, cy + 56);
}

// ==========================================
//       各關卡初始化與切換函式
// ==========================================
void startLevel1() {
  level = 1;
  playerSize = 50;
  bodySpacing = 48;
  
  walls.clear();
  flyingBombs.clear();
  showBomb = true;
  showHole = false;
  bombCount = 0;
  bodyLength = 0;
  isSpeedBoosted = false;
  speed = baseSpeed;
  pathHistory.clear();
  
  x = gameW / 2;
  y = height / 2;
  vx = 0;
  vy = 0;
  dirX = 1;
  dirY = 0;
  pathHistory.add(new PVector(x, y));
  
  for (int i = 0; i < targetWalls; i++) {
    spawnOneWall();
  }
  spawnBomb();
  spawnFood();
  spawnSpeedItem();
}

void enterLevel2() {
  level = 2;
  playerSize = 50;
  bodySpacing = 48;
  
  walls.clear();
  flyingBombs.clear();
  showBomb = false;
  showHole = false;
  pushWave = 1;
  pushCompleteCount = 0;
  bombCount = 0;
  bodyLength = 0;
  pathHistory.clear();
  
  x = gameW / 2;
  y = height / 2;
  vx = 0;
  vy = 0;
  dirX = 1;
  dirY = 0;
  pathHistory.add(new PVector(x, y));
  
  spawnWave(pushWave);
  spawnFood();
  spawnSpeedItem();
}

void enterLevel3() {
  level = 3;
  playerSize = 25;    // 蛇頭改為 25x25
  bodySpacing = 22;   // 身體跟隨間距配合縮小
  
  walls.clear();
  flyingBombs.clear();
  stones.clear();
  marks.clear();
  showBomb = false;
  showHole = false;
  bombCount = 0;
  bodyLength = 0;
  pathHistory.clear();
  
  // 玩家起點：迷宮左上角 (1, 1)
  x = 1 * cellW + cellW / 2.0;
  y = 1 * cellH + cellH / 2.0;
  vx = 0;
  vy = 0;
  dirX = 1;
  dirY = 0;
  pathHistory.add(new PVector(x, y));
  
  // 通關門 m.png 終點：迷宮右下角 (mazeCols-2, mazeRows-2)
  doorX = (mazeCols - 2) * cellW + cellW / 2.0;
  doorY = (mazeRows - 2) * cellH + cellH / 2.0;
  
  spawnFoodInMaze();
}

void drawSnakeBody(int currentGap, float segSize) {
  for (int i = bodyLength; i >= 1; i--) {
    int historyIndex = i * currentGap;
    if (historyIndex < pathHistory.size()) {
      PVector pos = pathHistory.get(historyIndex);
      PImage segmentImg = bodyImages[(i - 1) % bodyImages.length];
      image(segmentImg, pos.x, pos.y, segSize, segSize); 
    }
  }
}

void spawnWave(int count) {
  marks.clear();
  stones.clear();
  
  for (int i = 0; i < count; i++) {
    marks.add(createValidMark());
  }
  for (int i = 0; i < count; i++) {
    stones.add(createValidStone());
  }
}

PVector createValidMark() {
  float mx = 0, my = 0;
  int attempts = 0;
  boolean ok = false;
  while (!ok && attempts < 200) {
    attempts++;
    mx = random(50, gameW - 50);
    my = random(70, height - 50);
    if (dist(mx, my, x, y) < 80) continue;
    ok = true;
    for (PVector m : marks) {
      if (dist(mx, my, m.x, m.y) < 70) {
        ok = false;
        break;
      }
    }
  }
  return new PVector(mx, my);
}

PVector createValidStone() {
  float sx = 0, sy = 0;
  int attempts = 0;
  boolean ok = false;
  while (!ok && attempts < 200) {
    attempts++;
    sx = random(50, gameW - 50);
    sy = random(70, height - 50);
    if (dist(sx, sy, x, y) < 80) continue;
    ok = true;
    for (PVector m : marks) {
      if (dist(sx, sy, m.x, m.y) < 100) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;
    for (PVector s : stones) {
      if (dist(sx, sy, s.x, s.y) < 60) {
        ok = false;
        break;
      }
    }
  }
  return new PVector(sx, sy);
}

void drawItemGuidePanel() {
  rectMode(CORNER);
  imageMode(CENTER);
  
  fill(245, 247, 250);
  noStroke();
  rect(gameW, 0, panelW, height);
  
  stroke(180);
  strokeWeight(2);
  line(gameW, 0, gameW, height);
  
  fill(30);
  textAlign(CENTER, CENTER);
  textSize(19);
  text("第 " + level + " 關 道具欄", gameW + panelW / 2.0, 32);
  
  stroke(210);
  strokeWeight(1);
  line(gameW + 15, 55, width - 15, 55);
  
  if (level == 1) {
    drawGuideRow(img2, "炸彈", "拾取後按 F 鍵發射\n可炸開黑色牆壁缺口\n（最多持有 5 顆）", 90);
    drawGuideRow(img3, "變長蘋果", "吃下後蛇身增加 1 節\n集滿長度 10 開啟地洞", 160);
    drawGuideRow(img4, "加速火箭", "吃下後移動速度提升\n效果持續 10 秒", 230);
    drawGuideRow(imgHole, "神秘地洞", "長度達 10 隨機出現\n進入後通往第 2 關", 300);
    
    stroke(210);
    line(gameW + 15, 342, width - 15, 342);
    
    fill(80);
    textAlign(LEFT, TOP);
    textSize(12);
    textLeading(18);
    text("【第 1 關規則】\n• 方向鍵：移動（不可直接迴轉）\n• F 鍵：朝面對方向丟出炸彈\n• 撞到身體：長度歸零重來", gameW + 18, 352);
    
  } else if (level == 2) {
    drawGuideRow(img3, "變長蘋果", "吃下後蛇身增加 1 節\n（條件一：長度達 10）", 84);
    drawGuideRow(img4, "加速火箭", "吃下後移動速度提升\n效果持續 10 秒", 142);
    drawGuideRow(imgT, "石頭 (t)", "撞擊推動至 x 的位置\n（推到邊緣會銷毀重生）", 200);
    drawGuideRow(imgX, "目標地點 (x)", "推到後兩者同時消失\n清空後進入下一波", 258);
    drawGuideRow(imgHole, "神秘地洞", "滿足條件後出現\n進入後通往第 3 關", 316);
    
    stroke(210);
    line(gameW + 15, 352, width - 15, 352);
    
    fill(80);
    textAlign(LEFT, TOP);
    textSize(12);
    textLeading(17);
    text("【第 2 關過關條件】\n• 條件 1：蛇身長度達 10\n• 條件 2：完成 " + pushCompleteCount + "/" + targetPushCount + " 組推石頭\n• 死掉：所有計數歸零", gameW + 18, 362);
  }
  
  float btnX = gameW + panelW / 2.0;
  float btnY = height - 32;
  float btnW = panelW - 40;
  float btnH = 34;
  boolean btnHover = (mouseX > btnX - btnW/2 && mouseX < btnX + btnW/2 && mouseY > btnY - btnH/2 && mouseY < btnY + btnH/2);
  
  rectMode(CENTER);
  fill(btnHover ? color(70, 130, 220) : color(225, 230, 238));
  stroke(btnHover ? color(50, 110, 200) : color(195, 202, 212));
  strokeWeight(1);
  rect(btnX, btnY, btnW, btnH, 8);
  
  fill(btnHover ? 255 : 50);
  textAlign(CENTER, CENTER);
  textSize(13);
  text("返回選單 (按 M)", btnX, btnY);
  
  rectMode(CENTER);
  noStroke();
}

void drawGuideRow(PImage icon, String title, String desc, float centerY) {
  rectMode(CENTER);
  fill(255);
  stroke(215);
  strokeWeight(1);
  rect(gameW + 42, centerY, 46, 46, 8);
  
  if (icon != null) {
    image(icon, gameW + 42, centerY, 36, 36);
  }
  
  fill(20);
  textAlign(LEFT, TOP);
  textSize(13);
  text(title, gameW + 74, centerY - 22);
  
  fill(90);
  textSize(11);
  textLeading(15);
  text(desc, gameW + 74, centerY - 4);
}

boolean hitSelfBody(int currentGap) {
  for (int i = 2; i <= bodyLength; i++) {
    int historyIndex = i * currentGap;
    if (historyIndex < pathHistory.size()) {
      PVector pos = pathHistory.get(historyIndex);
      if (dist(x, y, pos.x, pos.y) < 32) {
        return true;
      }
    }
  }
  return false;
}

void drawPlayerHead() {
  image(img1, x, y, playerSize, playerSize);
  noFill();
  if (isSpeedBoosted) {
    stroke(255, 190, 0);
  } else {
    stroke(255, 40, 40);
  }
  strokeWeight(level == 3 ? 2 : 4);
  rect(x, y, playerSize + 2, playerSize + 2);
  noStroke();
}

void spawnHole() {
  int attempts = 0;
  do {
    xHole = random(50, gameW - 50);
    yHole = random(50, height - 50);
    attempts++;
  } while ((hitAnyWall(xHole, yHole, 75, 75) || dist(xHole, yHole, x, y) < 100) && attempts < 150);
}

void spawnSpeedItem() {
  int attempts = 0;
  do {
    x4 = random(40, gameW - 40);
    y4 = random(40, height - 40);
    attempts++;
  } while ((hitAnyWall(x4, y4, 60, 60) || (showBomb && dist(x4, y4, x2, y2) < 60) || dist(x4, y4, x3, y3) < 60 || dist(x4, y4, x, y) < 80) && attempts < 100);
}

void spawnFood() {
  int attempts = 0;
  do {
    x3 = random(40, gameW - 40);
    y3 = random(40, height - 40);
    attempts++;
  } while ((hitAnyWall(x3, y3, 60, 60) || (showBomb && dist(x3, y3, x2, y2) < 60) || dist(x3, y3, x4, y4) < 60 || dist(x3, y3, x, y) < 80) && attempts < 100);
}

void spawnBomb() {
  int attempts = 0;
  do {
    x2 = random(40, gameW - 40);
    y2 = random(40, height - 40);
    attempts++;
  } while ((hitAnyWall(x2, y2, 60, 60) || dist(x2, y2, x3, y3) < 60 || dist(x2, y2, x4, y4) < 60) && attempts < 100);
}

void explodeWall(int index, float bx, float by) {
  float[] w = walls.get(index);
  float wx = w[0];
  float wy = w[1];
  float ww = w[2];
  float wh = w[3];
  float currentID = w[4];
  
  walls.remove(index);
  float minPieceSize = 15;
  
  if (ww > wh) {
    float wallLeft = wx - ww / 2.0;
    float wallRight = wx + ww / 2.0;
    float holeLeft = bx - blastWidth / 2.0;
    float holeRight = bx + blastWidth / 2.0;
    
    float leftLen = holeLeft - wallLeft;
    if (leftLen > minPieceSize) {
      walls.add(new float[]{ wallLeft + leftLen / 2.0, wy, leftLen, wh, currentID });
    }
    
    float rightLen = wallRight - holeRight;
    if (rightLen > minPieceSize) {
      walls.add(new float[]{ holeRight + rightLen / 2.0, wy, rightLen, wh, currentID });
    }
  } else {
    float wallTop = wy - wh / 2.0;
    float wallBottom = wy + wh / 2.0;
    float holeTop = by - blastWidth / 2.0;
    float holeBottom = by + blastWidth / 2.0;
    
    float topLen = holeTop - wallTop;
    if (topLen > minPieceSize) {
      walls.add(new float[]{ wx, wallTop + topLen / 2.0, ww, topLen, currentID });
    }
    
    float bottomLen = wallBottom - holeBottom;
    if (bottomLen > minPieceSize) {
      walls.add(new float[]{ wx, holeBottom + bottomLen / 2.0, ww, bottomLen, currentID });
    }
  }
  
  boolean hasAnyPartLeft = false;
  for (int i = 0; i < walls.size(); i++) {
    if (walls.get(i)[4] == currentID) {
      hasAnyPartLeft = true;
      break;
    }
  }
  
  if (!hasAnyPartLeft) {
    spawnOneWall();
  }
}

void spawnOneWall() {
  boolean validPosition = false;
  int attempts = 0;
  
  while (!validPosition && attempts < 300) {
    attempts++;
    
    boolean isHorizontal = random(1) > 0.5;
    float w = isHorizontal ? wallLength : wallThickness;
    float h = isHorizontal ? wallThickness : wallLength;
    
    float wx = random(w / 2 + 25, gameW - w / 2 - 25);
    float wy = random(h / 2 + 25, height - h / 2 - 25);
    
    if (rectOverlap(wx, wy, w + 50, h + 50, gameW / 2, height / 2, playerSize, playerSize)) continue;
    if (rectOverlap(wx, wy, w + 40, h + 40, x, y, playerSize, playerSize)) continue;
    if (showBomb && rectOverlap(wx, wy, w + 30, h + 30, x2, y2, 50, 50)) continue;
    if (rectOverlap(wx, wy, w + 30, h + 30, x3, y3, 50, 50)) continue;
    if (rectOverlap(wx, wy, w + 30, h + 30, x4, y4, 50, 50)) continue;
    if (showHole && rectOverlap(wx, wy, w + 30, h + 30, xHole, yHole, 65, 65)) continue;
    
    boolean overlapOther = false;
    for (int j = 0; j < walls.size(); j++) {
      float[] other = walls.get(j);
      if (rectOverlap(wx, wy, w + 65, h + 65, other[0], other[1], other[2], other[3])) {
        overlapOther = true;
        break;
      }
    }
    
    if (!overlapOther) {
      walls.add(new float[]{ wx, wy, w, h, nextWallID });
      nextWallID++;
      validPosition = true;
    }
  }
}

boolean hitAnyWall(float cx, float cy, float cw, float ch) {
  return getHitWallIndex(cx, cy, cw, ch) != -1;
}

int getHitWallIndex(float cx, float cy, float cw, float ch) {
  for (int i = 0; i < walls.size(); i++) {
    float[] w = walls.get(i);
    if (rectOverlap(cx, cy, cw, ch, w[0], w[1], w[2], w[3])) {
      return i;
    }
  }
  return -1;
}

boolean rectOverlap(float x1, float y1, float w1, float h1, float x2, float y2, float w2, float h2) {
  return abs(x1 - x2) < (w1 + w2) / 2.0 && abs(y1 - y2) < (h1 + h2) / 2.0;
}

void mousePressed() {
  if (level == 0) {
    float cy = 325, w = 180, h = 165;
    if (mouseY > cy - h/2 && mouseY < cy + h/2) {
      if (mouseX > (width/2.0 - 210) - w/2 && mouseX < (width/2.0 - 210) + w/2) {
        startLevel1();
      } else if (mouseX > width/2.0 - w/2 && mouseX < width/2.0 + w/2) {
        enterLevel2();
      } else if (mouseX > (width/2.0 + 210) - w/2 && mouseX < (width/2.0 + 210) + w/2) {
        enterLevel3();
      }
    }
  } else if (level == 4) {
    if (mouseX > width/2.0 - 110 && mouseX < width/2.0 + 110 && mouseY > 360 - 24 && mouseY < 360 + 24) {
      level = 0;
    }
  } else if (level == 1 || level == 2) {
    float btnX = gameW + panelW / 2.0;
    float btnY = height - 32;
    float btnW = panelW - 40;
    float btnH = 34;
    if (mouseX > btnX - btnW/2 && mouseX < btnX + btnW/2 && mouseY > btnY - btnH/2 && mouseY < btnY + btnH/2) {
      level = 0;
    }
  }
}

void keyPressed() {
  if (level == 0) {
    if (key == '1') startLevel1();
    else if (key == '2') enterLevel2();
    else if (key == '3') enterLevel3();
    return;
  }
  
  if (key == 'm' || key == 'M') {
    level = 0;
    return;
  }
  
  // 方向控制（包含第 1、2、3 關皆不可直接 180 度迴轉）
  if (key == CODED) {
    boolean isStopped = (vx == 0 && vy == 0);
    
    if (keyCode == UP && (isStopped || dirY != 1)) {
      vx = 0; vy = -speed;
      dirX = 0; dirY = -1;
    } else if (keyCode == DOWN && (isStopped || dirY != -1)) {
      vx = 0; vy = speed;
      dirX = 0; dirY = 1;
    } else if (keyCode == LEFT && (isStopped || dirX != 1)) {
      vx = -speed; vy = 0;
      dirX = -1; dirY = 0;
    } else if (keyCode == RIGHT && (isStopped || dirX != -1)) {
      vx = speed; vy = 0;
      dirX = 1; dirY = 0;
    }
  }
  
  if (level == 1 && (key == 'f' || key == 'F') && bombCount > 0) {
    bombCount--;
    float[] newBomb = { x, y, dirX * bombSpeed, dirY * bombSpeed };
    flyingBombs.add(newBomb);
  }
}
