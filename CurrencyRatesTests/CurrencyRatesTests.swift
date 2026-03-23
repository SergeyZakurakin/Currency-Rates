//
//  CurrencyRatesTests.swift
//  CurrencyRatesTests
//
//  Created by Sergey Zakurakin on 3/16/26.
//

import Testing
import Foundation
@testable import CurrencyRates


@MainActor
struct CurrencyRatesTests {

    @Test func example() async throws {
        let vm = ExchangeViewModel(networkClient: MockNetworkClient())
        
        await vm.fetchRates()
        vm.updateFromAmount(from: "1")
        
        #expect(vm.toAmountText != "0")
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }
    
    @Test
    func swapCurrencies_changesFromAndToCurrencies() throws {
        // Arrange
        let vm = ExchangeViewModel(networkClient: MockNetworkClient())

        // Act
        
        let oldFrom = vm.state.fromCurrency
        let oldTo = vm.state.toCurrency
        
        // Assert
        
        #expect(vm.state.fromCurrency == oldTo)
        #expect(vm.state.toCurrency == oldFrom)
    }
    
    @Test
        func updateFromAmount_updatesInputAmount() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            
            // Act
            vm.updateFromAmount(from: "10")
            
            // Assert
            // Подсказка:
            // Проверь, что state.inputAmount стал 10.
            #expect(vm.state.inputAmount == 10)
            
            // #expect(...)
        }
        
        @Test
        func updateFromAmount_recalculatesTargetAmount() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            
            // Act
            vm.updateFromAmount(from: "1")
            
            // Assert
            // Подсказка:
            // Проверь, что toAmountText больше не "0"
            // или равен ожидаемому значению по курсу MXN.
            #expect(vm.toAmountText != "0")
        }
        
        @Test
        func updateToAmount_updatesSourceAmount() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            
            // Act
            vm.updateToAmount(from: "100")
            
            // Assert
            // Подсказка:
            // Проверь, что fromAmountText изменился
            // и не равен начальному значению "1".
            #expect(vm.fromAmountText != "1")
        }
        
        @Test
        func swapCurrencies_changesFromAndToCurrencies() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            let oldFrom = vm.state.fromCurrency
            let oldTo = vm.state.toCurrency
            
            // Act
            vm.swapCurrencies()
            
            // Assert

            #expect(oldFrom == oldTo)
            #expect(oldTo == oldFrom)
        }
        
        @Test
        func swapCurrencies_updatesExchangeRateDirection() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            let oldRate = vm.state.exchangeRate.rate
            
            // Act
            vm.swapCurrencies()
            
            // Assert
            // Подсказка:
            // Проверь, что новый курс не равен oldRate.
            // Можно ещё проверить, что он стал меньше 1,
            // если swap идёт из MXN в USD.
            #expect(vm.state.exchangeRate.rate != oldRate)
            #expect(vm.state.exchangeRate.rate < 1)
        }
        
        @Test
        func updateExchangeRate_usesTickerForSelectedCurrency() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            
            // Act
            // Подсказка:
            vm.state.toCurrency = .brl
            vm.updateExchangeRate()
            // Сначала поменяй toCurrency на другую валюту, например ARS или BRL.
            // Потом вызови updateExchangeRate().
            
            // Assert
            
            
            // Подсказка:
            // Проверь, что exchangeRate.rate стал равен курсу из mock для этой валюты.
            #expect(vm.state.exchangeRate.rate == Decimal(string: "5.20"))
        }
        
        @Test
        func updateFromAmount_withInvalidText_setsInputAmountToZero() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            
            // Act
            vm.updateFromAmount(from: "abc")
            
            // Assert
            // Подсказка:
            // Проверь, что state.inputAmount == 0.
            #expect(vm.state.inputAmount == 0)
        }
        
        @Test
        func updateToAmount_withInvalidText_resetsInputAmount() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            
            // Act
            vm.updateToAmount(from: "abc")
            
            // Assert
            // Подсказка:
            // Проверь, что state.inputAmount == 0.
            #expect(vm.state.inputAmount == 0)
        }
        
        @Test
        func textRate_containsSelectedCurrencies() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            
            // Act
            let text = vm.textRate
            
            // Assert
            // Подсказка:
            // Проверь, что text содержит fromCurrency.code и toCurrency.code.
            // Например через contains(...)
            #expect(text.contains(vm.state.fromCurrency.code))
            #expect(text.contains(vm.state.toCurrency.code))
        }
        
        @Test
        func convertedAmountText_returnsFormattedValue() async throws {
            // Arrange
            let vm = ExchangeViewModel(networkClient: MockNetworkClient())
            await vm.fetchRates()
            vm.updateFromAmount(from: "2")
            
            // Act
            let text = vm.convertedAmountText
            
            // Assert
            // Подсказка:
            // Проверь, что text не пустой и не равен "0".
            #expect(!text.isEmpty)
            #expect(text != "0")
        }
    
    

}
