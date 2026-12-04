//
//  KusudamaView.swift
//  Kusukusudama
//
//  Created by tanakarinna on 2026/10/07.
//

import SwiftUI

struct KusudamaView: View {
    @State private var isOpened = false
    let message: String
    var onRestart: () -> Void
    var body: some View {
        GeometryReader { geometry in
            let screenHeight = geometry.size.height
            let kusudamaMultiplier = 250.0 / 778.0
            let diameter = screenHeight * kusudamaMultiplier
            ZStack {
                TaremakuView(message: message)
                    .mask(alignment: .top) {
                        Rectangle()
                            .frame(height: isOpened ? 480 : 0)
                    }
                    .offset(y: 55)

                if isOpened {
                    ForEach(0..<25, id:\.self) { _ in
                        ConfettiView()
                    }
                }

                ZStack {
                    HalfCircleView(angle: isOpened ? 120 : 90, diameter: diameter)
                        .offset(x: isOpened ? -61 : 0)
                    HalfCircleView(angle: isOpened ? -120 : -90, diameter: diameter)
                        .offset(x: isOpened ? 61 : 0)
                }
                .offset(y:-180)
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
                .padding(16)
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
            .overlay {
                Circle()
                    .trim(from: 0, to: 0.5)
                    .stroke(Color(red: 0xC9/255, green: 0x8A/255, blue: 0x1B/255), lineWidth: 4)
            }
            .rotationEffect(.degrees(angle))
            .frame(width:diameter, height:diameter)
    }
}

private struct TaremakuView: View {
    let message: String
    var body: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color(red: 0xFB/255, green: 0xF3/255, blue: 0xE4/255))
            .frame(width:125,height:480)
            .overlay {
                VStack {
                    ForEach(Array(message).indices, id: \.self) { index in
                        Text(String(Array(message)[index]))
                            .foregroundStyle(Color(red: 0x5A/255, green: 0x3E/255, blue: 0x2B/255))
                            .font(.system(size: 24))
                    }
                }
            }
    }
}

private struct ConfettiView: View {
    @State private var isFall = false
    @State private var x = Double.random(in: -140...140)
    @State private var color = Color(red: Double.random(in: 0...1), green: Double.random(in: 0...1), blue: Double.random(in: 0...1))
    @State private var fallingDuration = Double.random(in: 0.8...1.8)
    @State private var rotationAngle = Double.random(in: 560...1000)
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: 10, height: 16)
            .rotation3DEffect(.degrees(isFall ? rotationAngle : 0), axis: (x: 1, y: 1, z: 0))
            .offset(x: x, y: isFall ? 500 : -200)
            .animation(.easeIn(duration: fallingDuration), value: isFall)
            .onAppear(){
                isFall = true
            }
    }
}

#Preview {
    KusudamaView(message: "１５文字だとちょうどいい大きさ", onRestart: {})
}
