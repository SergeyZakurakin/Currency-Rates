//
//  CurrencySheetView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI

// MARK: - Currency Selection Sheet
struct CurrencySheetView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCurrency = "MXN"
    
    let currencyItem : [CurrencyItem] =
    [CurrencyItem(code: "ARS", flag: "ARS"),
     CurrencyItem(code: "EURc", flag: "EURc"),
     CurrencyItem(code: "COP", flag: "COP"),
     CurrencyItem(code: "MXN", flag: "MXN"),
     CurrencyItem(code: "BRL", flag: "BRL")]
    
    var body: some View {
        ZStack {
            Color.gray.opacity(0.1)
                .ignoresSafeArea()
            VStack {
                HStack {
                    Text("Choose currency")
                        .font(.messina(.bold, size: 24))
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.black)
                            .font(.system(size: 20))
                    }
                }
                
                VStack(spacing: 20) {
                    ForEach(currencyItem) { item in
                        HStack {
                            Image(item.flag)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 24, height: 24)
                                .padding(8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.gray.opacity(0.1))
                                )
                            
                            Text(item.code)
                                .font(.messina(.semiBolt, size: 16))
                            
                            Spacer()
                            
                            Image(systemName: selectedCurrency == item.code ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20))
                                .foregroundStyle(selectedCurrency == item.code ? .green : .gray)
                        }
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.white)
                )
            }
            .padding(.horizontal, 16)
        }
    }
}


#Preview {
    CurrencySheetView()
}
