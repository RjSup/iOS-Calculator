//
//  ContentView.swift
//  calcu
//
//  Created by Ryan on 27/12/2025.
//

import SwiftUI

enum CalcButton: Hashable {
    // possible buttons
    case number(Int)
    case add
    case subtract
    case multiply
    case divide
    case clear
    case empty
    case equals
}

extension CalcButton: Identifiable {
    // strings for buttons
    var title: String {
        switch self {
        case .number(let number):
            return String(number)
        case .add:
            return "+"
        case .subtract:
            return "-"
        case .multiply:
            return "x"
        case .divide:
            return "/"
        case .clear:
            return "AC"
        case .equals:
            return "="
        case .empty:
            return ""
        }
    }
    var id: String { title }
}

extension CalcButton {
    // what color the button should be
    var backgroundColor: Color {
        switch self {
        case .add, .subtract, .multiply, .divide, .equals:
            return .orange
        case .clear:
            return .gray
        case .empty:
            return .clear
        case .number:
            return Color(red: 0.31, green: 0.31, blue: 0.31)
        }
    }
}

struct ContentView: View {
    // the number displayed
    @State private var display = "0"
    
    @State private var calcGhost = "0";
    // first number pressed
    @State private var firstNumber: Int? = nil
    // which operation was chosen
    @State private var chosenOperation: CalcButton? = nil
    // is typing number
    @State private var isTyping: Bool = false
    
    @State private var didPressEquals: Bool = false
    
    // all possible buttons
    let buttonLayout: [[CalcButton]] = [
        [.number(7), .number(8), .number(9), .multiply],
        [.number(4), .number(5), .number(6), .subtract],
        [.number(1), .number(2), .number(3), .add],
        [.clear, .number(0), .equals, .divide],
    ]
    
    // how the columns are arranged
    let columns = Array(repeating: GridItem(.flexible(), spacing: 20), count: 4)

    var body: some View {
        // make everything black background
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            // display chosen options and answer
            VStack {
                Spacer()
                
                VStack {
                    // only show calc history if equals pressed
                    if didPressEquals {
                        Text(calcGhost)
                            .font(.system(size: 40))
                            .foregroundColor(.gray)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding()
                    }
                    
                    Text(display)
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding()
                }
                .padding()

                // buttons to choose numbers and calc
                LazyVGrid(columns: columns, spacing: 20) {
                    // for each item in available buttons
                    ForEach(buttonLayout, id: \.self) { row in
                        // for each row put a button
                        ForEach(row, id: \.self) { button in
                            // the button
                            ButtonView(button: button) {
                                // handle operations
                                didTap(button)
                            }
                        }
                    }
                }
                .padding()
            }
        }
    }
    
    func didTap(_ button: CalcButton) {
        switch button {
        
        // handle numbr pressing
        case .number(let value):
            if isTyping {
                display += String(value)
            } else {
                display = String(value)
                isTyping = true
            }
            
        case .add, .subtract, .multiply, .divide:
            // put the first number to the dispaly
            firstNumber = Int(display)
            // the button pressed is the operation to do
            chosenOperation = button
            isTyping = false
        
        // when equals pressed
        case .equals:
            // take first number
            guard let first = firstNumber,
                  // take operand
                  let operation = chosenOperation,
                  // take scond number
                  let second = Int(display) else { return }
            
            // store the result
            let result: Int
            
            // switch on the operation and do the calculation
            switch operation {
            case .add:
                result = add(numberOne: first, numberTwo: second)
            case .subtract:
                result = subtract(numberOne: first, numberTwo: second)
            case .multiply:
                result = multiply(numberOne: first, numberTwo: second)
            case .divide:
                result = divide(numberOne: first, numberTwo: second)
            default:
                return
            }
            
            // chekc if equals pressed to allows ghost to show
            didPressEquals = true
            // format the ghost value
            calcGhost = "\(first) \(operation.title) \(second)"
            // display the result calculation
            display = String(result)
            isTyping = false
            firstNumber = nil
            chosenOperation = nil
            
        case .clear:
            clear()
            
        case .empty:
            break
        }
    }
    
    // adding
    func add(numberOne: Int, numberTwo: Int) -> Int {
        return Int(numberOne + numberTwo)
    }
    
    // subtracting
    func subtract(numberOne: Int, numberTwo: Int) -> Int {
        return Int(numberOne - numberTwo)
    }
    
    // multiply
    func multiply(numberOne: Int, numberTwo: Int) -> Int {
        return Int(numberOne * numberTwo)
    }
    
    // divide
    func divide(numberOne: Int, numberTwo: Int) -> Int {
        // probably gotta fix
        return Int(numberOne / numberTwo)
    }
    
    func equals() -> Int {
        return 0
    }
    
    // clear
    func clear() {
        display = "0"
        isTyping = false
        firstNumber = nil
        chosenOperation = nil
        calcGhost = "0"
        didPressEquals = false
    }
    
}

// button style and logic
struct ButtonView: View {
    // individual buttons
    let button: CalcButton
    // operand value for action
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(button.title)
                .font(.largeTitle)
                .foregroundColor(.white)
                .frame(width: 80, height: 80)
                .background(button.backgroundColor)
                .clipShape(Circle())
        }
        .disabled(button == .empty)
    }
}

#Preview {
    ContentView()
}

