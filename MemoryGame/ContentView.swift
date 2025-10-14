//
//  ContentView.swift
//  MemoryGame
//
//  Created by user286640 on 10/13/25.
//

import SwiftUI

struct Card: Identifiable {
    let id = UUID()
    let content: String
    var isFaceUp: Bool = false
    var isMatched: Bool = false
}

struct CardView: View {
    let card: Card

    var body: some View {
        ZStack {
            if card.isFaceUp || card.isMatched {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white)
                    .overlay(
                        Text(card.content)
                            .font(.largeTitle)
                    )
                    .shadow(radius: 5)
            } else {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue)
            }
        }
        .aspectRatio(2/3, contentMode: .fit)
                .frame(maxWidth: .infinity)
    }
}


struct ContentView: View {
    @State private var cards: [Card] = []
    @State private var firstSelectedIndex: Int? = nil
    @State private var numberOfPairs = 3
    @State private var picker = false


    let allEmojis = ["🐶", "🐱", "🐭", "🐹", "🐰", "🦊", "🐻", "🐼"]

    var body: some View {
        VStack {
            HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        // Orange Button
                        Button("Choose size") {
                            withAnimation {
                                picker.toggle()
                            }
                        }
                        .font(.headline)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .shadow(radius: 4)

                        // Dropdown Menu
                        if picker {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach([3, 6, 10], id: \.self) { pair in
                                    Button("\(pair) Pairs") {
                                        numberOfPairs = pair
                                        resetGame()
                                        withAnimation {
                                            picker = false
                                        }
                                    }
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 12)
                                    .background(numberOfPairs == pair ? Color.gray.opacity(0.2) : Color.clear)
                                    .cornerRadius(6)
                                }
                            }
                            .background(Color.white)
                            .cornerRadius(8)
                            .shadow(radius: 3)
                        }
                    }

                    Spacer()

                    // Green Button
                    Button("Reset Game") {
                        resetGame()
                    }
                    .font(.headline)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 16)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .shadow(radius: 4)
                }
                .padding(.horizontal)
                .padding(.top)

                Spacer()

            ScrollView {
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 10) {
                    ForEach(cards.indices, id: \.self) { index in
                        CardView(card: cards[index])
                            .opacity(cards[index].isMatched ? 0 : 1)
                            .allowsHitTesting(!cards[index].isMatched)
                            .onTapGesture {
                                handleTap(on: index)
                            }
                    }
                }
                .padding()
            }

            
        }
        .onAppear {
            resetGame()
        }
    }

    func resetGame() {
        let chosenEmojis = allEmojis.shuffled().prefix(numberOfPairs)
        let pairedCards = (chosenEmojis + chosenEmojis).shuffled().map { Card(content: $0) }
        cards = pairedCards
        firstSelectedIndex = nil
    }

    func handleTap(on index: Int) {
        guard !cards[index].isFaceUp && !cards[index].isMatched else { return }

        cards[index].isFaceUp = true

        if let firstIndex = firstSelectedIndex {
            if cards[firstIndex].content == cards[index].content {
                cards[firstIndex].isMatched = true
                cards[index].isMatched = true
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    cards[firstIndex].isFaceUp = false
                    cards[index].isFaceUp = false
                }
            }
            firstSelectedIndex = nil
        } else {
            firstSelectedIndex = index
        }
    }
}


#Preview {
    ContentView()
}
