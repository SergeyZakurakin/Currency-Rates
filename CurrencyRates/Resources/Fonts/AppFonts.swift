//
//  AppFonts.swift
//  CurrencyRates
//
//  Created by Sergey Zakurakin on 3/7/26.
//

import SwiftUI

enum AppFonts: String {
    case semiBolt = "MessinaSans-Bold"
    case bold = "MessinaSans-Semibolt"
}

extension Font {
    static func messina(_ name: AppFonts, size: CGFloat) -> Font {
        .custom(name.rawValue, size: size)
    }
    
    
        
}
