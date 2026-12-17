//
//  KusudamaView.swift
//  Kusukusudama
//
//  Created by tanakarinna on 2026/10/07.
//

import SwiftUI

private let baseScreenHeight = 778.0 // iPhone17Proのセーフエリアの高さ

struct KusudamaView: View {
    @State private var isOpened = false
    let message: String
    var onRestart: () -> Void
    var body: some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height
            let diameterToHeightRatio = 250.0 / baseScreenHeight
            let diameter = screenHeight * diameterToHeightRatio
            let taremakuHeightToHeightRatio = 480.0 / baseScreenHeight
            let taremakuHeight = screenHeight * taremakuHeightToHeightRatio
            let taremakuPositionToHeightRatio = 55.0 / baseScreenHeight
            let taremakuPosition = screenHeight * taremakuPositionToHeightRatio
            let circleHeightToHeightRatio = -180.0 / baseScreenHeight
            let circleHeight = screenHeight * circleHeightToHeightRatio
            let circleOpenPositionToHeightRatio = 61.0 / baseScreenHeight
            let circleOpenPosition = screenHeight * circleOpenPositionToHeightRatio
            ZStack {
                TaremakuView(message: message, taremakuHeight: taremakuHeight, screenHeight: screenHeight)
                    .mask(alignment: .top) {
                        Rectangle()
                            .frame(height: isOpened ? taremakuHeight : 0)
                    }
                    .offset(y: taremakuPosition)

                if isOpened {
                    ForEach(0..<25, id:\.self) { _ in
                        ConfettiView(screenHeight: screenHeight)
                    }
                }

                ZStack {
                    HalfCircleView(angle: isOpened ? 120 : 90, diameter: diameter)
                        .offset(x: isOpened ? -circleOpenPosition : 0)
                    HalfCircleView(angle: isOpened ? -120 : -90, diameter: diameter)
                        .offset(x: isOpened ? circleOpenPosition : 0)
                }
                .offset(y: circleHeight)
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.3)) {
                        isOpened.toggle()
                    }
                }
                .sensoryFeedback(.impact(weight: .heavy), trigger: isOpened)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .topLeading) {
                Button {
                    onRestart()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(.glass)
                .padding(16) // 画面の端からの余白はどの機種でも揃えるためにあえて固定値
            }
        }
    }

}

private struct HalfCircleView: View {
    let angle: Double
    let diameter: Double
    var body: some View {
        Circle()
            .trim(from: 0, to: 0.5)
            .fill(Color(red: 0xF2/255, green: 0xB5/255, blue: 0x3B/255))
            .rotationEffect(.degrees(angle))
            .frame(width:diameter, height:diameter)
    }
}

private struct TaremakuView: View {
    let message: String
    let taremakuHeight: Double
    let screenHeight: Double
    let taremakuWidthToHeightRatio = 125.0 / baseScreenHeight
    let taremakuCornerRadiusToHeightRatio = 6 / baseScreenHeight
    let taremakuFontSizeToHeightRatio = 24 / baseScreenHeight
    let punctuationOffsetToFontSizeRatio = 9.0 / 24.0
    var body: some View {
        let taremakuWidth = screenHeight * taremakuWidthToHeightRatio
        let taremakuRadius = screenHeight * taremakuCornerRadiusToHeightRatio
        let taremakuFontSize = screenHeight * taremakuFontSizeToHeightRatio
        let punctuationOffset = taremakuFontSize * punctuationOffsetToFontSizeRatio
        RoundedRectangle(cornerRadius: taremakuRadius)
            .fill(Color(red: 0xFB/255, green: 0xF3/255, blue: 0xE4/255))
            .frame(width: taremakuWidth, height: taremakuHeight)
            .overlay {
                VStack {
                    ForEach(Array(message).indices, id: \.self) { index in
                        let isLongVowel = String(Array(message)[index]) == "ー" || String(Array(message)[index]) == "-"
                        let isPunctuation = String(Array(message)[index]) == "、" || String(Array(message)[index]) == "。" || String(Array(message)[index]) == "," || String(Array(message)[index]) == "."
                        Text(String(Array(message)[index]))
                            .foregroundStyle(Color(red: 0x5A/255, green: 0x3E/255, blue: 0x2B/255))
                            .font(.system(size: taremakuFontSize))
                            .rotationEffect(.degrees(isLongVowel ? 90 : 0))
                            .offset(x: isPunctuation ? punctuationOffset : 0, y: isPunctuation ? -punctuationOffset : 0)
                    }
                }
            }
    }
}

private struct ConfettiView: View {
    let screenHeight: Double
    let confettiXPositionToHeightRatio = 140.0 / baseScreenHeight
    let confettiFallEndOffsetToHeightRatio = 500.0 / baseScreenHeight
    let confettiFallStartOffsetToHeightRatio = -200.0 / baseScreenHeight
    @State private var isFall = false
    @State private var horizontalRatio = Double.random(in: -1...1)
    @State private var color = Color(red: Double.random(in: 0...1), green: Double.random(in: 0...1), blue: Double.random(in: 0...1))
    @State private var fallingDuration = Double.random(in: 0.8...1.8)
    @State private var rotationAngle = Double.random(in: 560...1000)
    var body: some View {
        let horizontalOffset = horizontalRatio * screenHeight * confettiXPositionToHeightRatio
        let fallEndOffset = screenHeight * confettiFallEndOffsetToHeightRatio
        let fallStartOffset = screenHeight * confettiFallStartOffsetToHeightRatio
        Rectangle()
            .fill(color)
            .frame(width: 10, height: 16)
            .rotation3DEffect(.degrees(isFall ? rotationAngle : 0), axis: (x: 1, y: 1, z: 0))
            .offset(x: horizontalOffset, y: isFall ? fallEndOffset : fallStartOffset)
            .animation(.easeIn(duration: fallingDuration), value: isFall)
            .onAppear(){
                isFall = true
            }
    }
}

#Preview {
    KusudamaView(message: "あ、おめでとう.", onRestart: {})
}
