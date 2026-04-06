//
//  CurrencyRatesTests.swift
//  CurrencyRatesTests
//
//  Created by Sergey Zakurakin on 3/16/26.
//



import Testing
import Foundation
@testable import CurrencyRates

// MARK: - TestError
// Это простая ошибка только для тестов.
// Нужна, чтобы проверить сценарий, когда сеть "падает".
enum TestError: Error {
    case stubFailure
}

// MARK: - StubNetworkClient
// STUB нужен тогда, когда мы хотим сами заранее решить,
// какие данные вернет сеть.
//
// Простыми словами:
// "Не ходи в интернет. Вот тебе готовые данные, работай с ними."
final class StubNetworkClient: NetworkClientProtocol {
    
    // Здесь мы храним либо успешный результат ([Ticker]),
    // либо ошибку.
    let result: Result<[Ticker], Error>
    
    init(result: Result<[Ticker], Error>) {
        self.result = result
    }
    
    func fetchData() async throws -> [Ticker] {
        switch result {
        case .success(let tickers):
            return tickers
        case .failure(let error):
            throw error
        }
    }
}

// MARK: - MockNetworkClient
// MOCK нужен тогда, когда мы хотим проверить:
// был ли вообще вызван метод fetchData()
// и сколько раз он был вызван.
//
// Простыми словами:
// "Я не только подставляю данные, я еще слежу,
// обращались ко мне или нет."
final class MockNetworkClient: NetworkClientProtocol {
    
    // Флаг: вызывался ли fetchData()
    private(set) var fetchDataCalled = false
    
    // Сколько раз вызывался fetchData()
    private(set) var fetchDataCallCount = 0
    
    // Какие данные вернуть, если метод вызовут
    var tickersToReturn: [Ticker] = []
    
    func fetchData() async throws -> [Ticker] {
        fetchDataCalled = true
        fetchDataCallCount += 1
        return tickersToReturn
    }
}

@MainActor
struct CurrencyRatesTests {
    
    // MARK: - Helpers
    
    // Этот helper нужен, чтобы не писать один и тот же массив
    // тикеров в каждом тесте.
    //
    // ВАЖНО:
    // Если у тебя у Ticker другие поля, поменяй только этот блок.
    //
    // Например, если у тебя не symbol/price, а ticker/lastPrice,
    // просто исправь здесь создание объектов Ticker.
    
    private func makeTickers() -> [Ticker] {
        [
            Ticker(
                ask: "17.70",
                bid: "17.69",
                book: "usdc_mxn"
            ),
            Ticker(
                ask: "3802.98",
                bid: "3761.83",
                book: "usdc_cop"
            ),
            Ticker(
                ask: "5.20",
                bid: "5.15",
                book: "usdc_brl"
            )
        ]
    }
    
    // Готовый успешный stub.
    // Используем его, когда хотим, чтобы "сеть" вернула тестовые данные.
    private func makeSuccessStub() -> StubNetworkClient {
        StubNetworkClient(result: .success(makeTickers()))
    }
    
    // MARK: - fetchRates
    
    @Test
    func fetchRates_callsNetworkClient() async throws {
        // GIVEN
        // Создаем mock, чтобы проверить:
        // вызывался ли network client.
        let mock = MockNetworkClient()
        mock.tickersToReturn = makeTickers()
        
        // Передаем mock во ViewModel через Dependency Injection.
        let vm = ExchangeViewModel(networkClient: mock)
        
        // WHEN
        // Вызываем метод, который должен сходить в сеть.
        await vm.fetchRates()
        
        // THEN
        // Проверяем, что fetchData() действительно вызвался.
        #expect(mock.fetchDataCalled == true)
        #expect(mock.fetchDataCallCount == 1)
    }
    
    @Test
    func fetchRates_loadsRatesSuccessfully() async throws {
        // GIVEN
        // Используем stub, чтобы вернуть заранее известные данные.
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        
        // WHEN
        await vm.fetchRates()
        
        // THEN
        // Проверяем, что курс стал больше 0.
        // Это значит, что данные подгрузились и обработались.
        #expect(vm.state.exchangeRate.rate > 0)
    }
    
    @Test
    func fetchRates_whenNetworkFails_doesNotCrash() async throws {
        // GIVEN
        // Здесь мы специально подставляем ошибку,
        // чтобы проверить поведение при неудачном запросе.
        let failingStub = StubNetworkClient(result: .failure(TestError.stubFailure))
        let vm = ExchangeViewModel(networkClient: failingStub)
        
        // WHEN
        await vm.fetchRates()
        
        // THEN
        // Этот тест проверяет хотя бы то, что приложение не падает.
        // Идеально было бы проверить state.error или errorMessage,
        // если они есть у тебя во ViewModel.
        #expect(true)
    }
    
    // MARK: - updateFromAmount
    
    @Test
    func updateFromAmount_updatesInputAmount() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        
        // WHEN
        vm.updateFromAmount(from: "10")
        
        // THEN
        // Проверяем, что введенное число сохранилось в state.
        #expect(vm.state.inputAmount == 10)
    }
    
    @Test
    func updateFromAmount_withInvalidText_setsInputAmountToZero() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        
        // WHEN
        // Передаем не число
        vm.updateFromAmount(from: "abc")
        
        // THEN
        // Ожидаем, что inputAmount станет 0.
        #expect(vm.state.inputAmount == 0)
    }
    
    @Test
    func updateFromAmount_recalculatesTargetAmount() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        
        // WHEN
        // Вводим 1 единицу исходной валюты
        vm.updateFromAmount(from: "1")
        
        // THEN
        // Проверяем, что целевая сумма пересчиталась.
        // Пока мягкая проверка: просто не пусто и не "0".
        #expect(!vm.toAmountText.isEmpty)
        #expect(vm.toAmountText != "0")
    }
    
    // MARK: - updateToAmount
    
    @Test
    func updateToAmount_updatesSourceAmount() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        
        // WHEN
        vm.updateToAmount(from: "100")
        
        // THEN
        // Проверяем, что исходная сумма пересчиталась.
        #expect(!vm.fromAmountText.isEmpty)
        #expect(vm.fromAmountText != "1")
    }
    
    @Test
    func updateToAmount_withInvalidText_resetsInputAmount() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        
        // WHEN
        vm.updateToAmount(from: "abc")
        
        // THEN
        #expect(vm.state.inputAmount == 0)
    }
    
    // MARK: - swapCurrencies
    
    @Test
    func swapCurrencies_changesFromAndToCurrencies() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        
        // Сохраняем старые значения,
        // чтобы потом проверить, что они поменялись местами.
        let oldFrom = vm.state.fromCurrency
        let oldTo = vm.state.toCurrency
        
        // WHEN
        vm.swapCurrencies()
        
        // THEN
        // После swap from должен стать oldTo,
        // а to должен стать oldFrom.
        #expect(vm.state.fromCurrency == oldTo)
        #expect(vm.state.toCurrency == oldFrom)
    }
    
    @Test
    func swapCurrencies_updatesExchangeRateDirection() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        let oldRate = vm.state.exchangeRate.rate
        
        // WHEN
        vm.swapCurrencies()
        
        // THEN
        // Проверяем, что после swap курс поменялся.
        #expect(vm.state.exchangeRate.rate != oldRate)
    }
    
    // MARK: - updateExchangeRate
    
    @Test
    func updateExchangeRate_usesTickerForSelectedCurrency() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        
        // WHEN
        // Меняем целевую валюту на BRL
        vm.state.toCurrency = .brl
        vm.updateExchangeRate()
        
        // THEN
        // Проверяем, что ViewModel взял правильный курс из тикеров.
        // В наших тестовых данных USDBRL = 5.20
        #expect(vm.state.exchangeRate.rate == Decimal(string: "5.20"))
    }
    
    // MARK: - textRate
    
    @Test
    func textRate_containsSelectedCurrencies() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        
        // WHEN
        let text = vm.textRate
        
        // THEN
        // Проверяем, что строка содержит коды валют.
        #expect(text.contains(vm.state.fromCurrency.code))
        #expect(text.contains(vm.state.toCurrency.code))
    }
    
    // MARK: - convertedAmountText
    
    @Test
    func convertedAmountText_returnsFormattedValue() async throws {
        // GIVEN
        let vm = ExchangeViewModel(networkClient: makeSuccessStub())
        await vm.fetchRates()
        vm.updateFromAmount(from: "2")
        
        // WHEN
        let text = vm.convertedAmountText
        
        // THEN
        // Проверяем, что форматированный текст не пустой.
        #expect(!text.isEmpty)
        #expect(text != "0")
    }
}
