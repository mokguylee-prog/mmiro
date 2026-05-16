# mmiro — Micro Mouse Simulator

macOS용 Micromouse 대회 시뮬레이터. 16×16 표준 미로에서 다양한 탐색 알고리즘이 목표(중앙 2×2)까지 경로를 찾는 과정을 실시간으로 시각화합니다.

![mmiro 실행 화면](docs/screenshot.png)
![mmiro 실행 화면](docs/screenshot2.png)
---

## 기능

### 알고리즘 (11종)
| 알고리즘 | 특징 |
|---|---|
| **Flood Fill** | 목표에서 BFS 거리값 계산, 항상 낮은 값으로 이동 |
| **Left / Right Wall Follower** | 벽을 따라 이동 (단순 연결 미로) |
| **A\*** | 맨해튼 휴리스틱 기반 최단 경로 |
| **BFS** | 너비 우선 탐색, 최단 경로 보장 |
| **DFS** | 깊이 우선 탐색 |
| **OnlyPoint** | 미방문 셀 우선, 막히면 시계방향 탈출 |
| **Tremaux** | 통로 방문 횟수 표시, 모든 미로 완전 탐색 보장 |
| **Dead End Filling** | 막다른 길 제거 후 남은 경로로 직행 |
| **Dijkstra** | 방향 전환 패널티 포함, 꺾임 최소화 경로 |
| **Pledge** | 회전 카운터 기반, 루프·방 탈출 가능한 벽 추종 |

### 미로
- **프리셋**: Empty / Classic(대회풍) / Spiral(나선형)
- **랜덤 생성**: Recursive Backtracker(긴 복도) / Prim's(짧은 분기)

### 시각화
- Flood Fill 거리값 오버레이
- 이동 경로 트레일
- 발견된 벽 점선
- 센서 범위 강조
- 탐색 완료 후 실제 최단 경로 하이라이트
- **비교 모드**: 두 알고리즘을 동시에 실행하여 스텝 수·방문 셀 수 비교

---

## 실행 방법

### Xcode
```bash
open Package.swift
```

### 빌드 스크립트
```bash
./build.sh          # debug 빌드 → ../mmiro.app 생성
./build.sh run      # 빌드 + 즉시 실행
./build.sh release  # 릴리즈 빌드
./build.sh clean    # 빌드 산출물 삭제
```

### 백업
```bash
./backup.sh         # ~/Backups/mmiro/ 에 타임스탬프 압축 백업 (최근 10개 유지)
```

---

## 개발 환경

- macOS 14 이상
- Swift 5.9 / Xcode 15 이상
- SwiftUI (Swift Package Manager)
