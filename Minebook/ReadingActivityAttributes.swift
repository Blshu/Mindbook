//
//  ReadingActivityAttributes.swift
//  Mindbook
//
//  Created by 블슈 on 11/29/26.
//


import ActivityKit
import Foundation

struct ReadingActivityAttributes: ActivityAttributes {
    // Live Activity가 끝날 때까지 바뀌지 않는 고정 값
    public struct ContentState: Codable, Hashable {
        // 읽는 도중 실시간으로 바뀌는 값 (페이지 넘길 때마다 업데이트!)
        var currentIndex: Int      // 현재 몇 번째 명언인지 (1부터 시작)
        var totalCount: Int        // 전체 명언 개수
        var currentQuote: String   // 현재 읽고 있는 문장 미리보기
    }
    
    var bookTitle: String          // 명언집 제목
    var colorName: String          // 포인트 컬러 이름
}