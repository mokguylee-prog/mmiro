# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

macOS SwiftUI Micromouse 대회 시뮬레이터. 16×16 표준 미로에서 여러 탐색 알고리즘(Flood Fill, Wall Follower, A*, DFS/BFS)을 시각적으로 비교한다.

## Commands

```bash
# 빌드
swift build

# Xcode에서 열기 (패키지 더블클릭 또는 CLI)
open Package.swift
```

> `swift run`은 macOS SwiftUI 앱에서 작동하지 않는다. 반드시 Xcode에서 실행.

## Architecture

```
Sources/mmiro/
├── mmiroApp.swift          # @main App 진입점
├── Models/
│   ├── Direction.swift     # north/east/south/west enum + offset/angle
│   ├── Position.swift      # (col, row) 구조체, moved(_:), manhattanDistance
│   ├── Cell.swift          # walls(실제) / knownWalls(발견된) / visited
│   ├── Maze.swift          # 16x16 [[Cell]], MazePreset enum, MazeBuilder
│   └── Mouse.swift         # 위치·방향·경로·스텝 카운트
├── Algorithms/
│   ├── MazeSolvingAlgorithm.swift  # protocol + AlgorithmType enum (factory)
│   ├── FloodFill.swift             # BFS 거리맵, 발견 벽 발생 시 재계산
│   ├── WallFollower.swift          # left/right 옵션 상태머신
│   ├── AStar.swift                 # knownMaze 기준, 새 벽 발견 시 재계획
│   └── DFSBFSSearch.swift          # useBFS 플래그로 두 알고리즘 공유
├── ViewModels/
│   └── SimulationViewModel.swift   # @MainActor ObservableObject, Timer, 상태관리
└── Views/
    ├── ContentView.swift            # HStack(MazeView | ControlPanelView)
    ├── MazeView.swift               # Canvas 렌더링 (벽·마우스·경로·Flood값)
    └── ControlPanelView.swift       # 알고리즘 선택, 재생/일시정지/스텝, 속도
```

## Key Design Decisions

- **이중 벽 구조**: `Cell.walls`(실제 미로) vs `Cell.knownWalls`(마우스가 발견한 것) — 알고리즘은 `knownMaze`만 접근하여 실제 탐색 과정을 재현
- **좌표계**: `row 0 = 맨 위`, `row 15 = 맨 아래`. 시작점 `(col:0, row:15)`, 목표는 중앙 2×2 `(7-8, 7-8)`
- **알고리즘 교체**: `AlgorithmType.make()` 팩토리 하나로 모든 구현체 생성
- **Wall Follower는 `actualMaze` 사용**: 실제 로봇처럼 센서로 직접 벽을 느끼는 방식이므로 실제 벽 기준
- **타이머**: `SimulationViewModel.speed` (0.5~20 step/s) 변경 시 타이머 재스케줄

## Maze Presets

`MazeBuilder`에서 3개 제공. 새 프리셋 추가 시 `MazePreset` enum과 `MazeBuilder`에 동시 추가.
