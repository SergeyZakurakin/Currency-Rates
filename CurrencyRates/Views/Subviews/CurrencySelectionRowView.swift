//
//  CurrencySelectionRowView.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI


struct CurrencySelectionRowView: View {
    let flag: String
    @Binding var showCurrencySheet: Bool
    
    var body: some View {
        HStack {
            Image(flag)
                .resizable()
                .scaledToFill()
                .frame(width: 24, height: 24)
                .clipShape(Circle())
            
            Text("MXN")
                .font(.messina(.semiBolt, size: 16))
            
            Button {
                showCurrencySheet = true
            } label: {
                Image(systemName: "chevron.down")
                    .foregroundStyle(.black)
            }
            
            Spacer()
            Text("$184,065.59")
                .font(.messina(.semiBolt, size: 16))
        }
        .padding()
        .frame(height: 66)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .foregroundStyle(.white)
        )
    }
}

#Preview {
    @Previewable @State var showCurrencySheet: Bool = false
    CurrencySelectionRowView(flag: "MXN", showCurrencySheet: $showCurrencySheet)
}
