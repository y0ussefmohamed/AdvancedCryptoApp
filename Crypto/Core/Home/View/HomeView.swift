//
//  HomeView.swift
//  Crypto
//
//  Created by Youssef Mohamed on 13/01/2026.
//

import SwiftUI

struct HomeView: View
{
    @EnvironmentObject private var viewModel: HomeViewModel
    
    // For Transistion
    @State private var showPortfolio: Bool = false
    
    // For Sorting
    @State private var sortCoinsRank: Bool = true
    @State private var sortCoinsPrice: Bool = true
    @State private var sortCoinsHoldings: Bool = true
    
    // For Segue
    @State private var selectedCoin: CoinModel? = nil
    @State private var showCoinDetails: Bool = false
    
    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()
                .sheet(isPresented: $viewModel.showPortfolioView) { PortfolioView().environmentObject(viewModel)
                }
                .sheet(isPresented: $viewModel.showSettingsView) {
                    SettingsView()
                }
            
            VStack {
                VStack(spacing: 1) {
                    homeHeader
                    
                    HomeStatsView(showPortfolio: $showPortfolio)
                    SearchBarView(textField: $viewModel.searchText)
                    
                    columnTitles.padding(.trailing, 5)
                    if(!showPortfolio) {
                        coinsList 
                            .transition(.move(edge: .leading))
                    }
                    else {
                        portfolioCoinsList
                            .transition(.move(edge: .trailing))
                    }
                }
                
                Spacer()
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationDestination(isPresented: $showCoinDetails) {
            CoinDetailLoadingView(coin: $selectedCoin)
        }
    }
}

extension HomeView {
    private var homeHeader: some View {
        HStack {
            CircleButtonView(iconName: showPortfolio ? "plus" : "info")
                .animation(.none, value: showPortfolio)
                .onTapGesture {
                    if !showPortfolio {
                        viewModel.showSettingsView.toggle()
                    } else {
                        viewModel.showPortfolioView.toggle()
                    }
                }
                .background(
                    CircleButtonAnimationView(animate: $showPortfolio)
                )
            
            Spacer()
            
            Text(showPortfolio ? "Portfolio" : "Live Prices")
                .font(.headline)
                .fontWeight(.heavy)
                .foregroundStyle(Color.theme.accent)
                .animation(.none)
            
            Spacer()
            
            CircleButtonView(iconName: "chevron.right")
                .rotationEffect(Angle(degrees: showPortfolio ? 180 : 0))
                .onTapGesture {
                    withAnimation(.spring()) {
                        showPortfolio.toggle()
                    }
                }
        }
    }
    
    private var columnTitles: some View {
        HStack {
            HStack(spacing: 4) {
                Text("Coin")
                    .padding(.leading)
                
                Button {
                    withAnimation(.linear(duration: 1.5)) {
                        sortCoinsRank.toggle()
                        viewModel.sortOption = sortCoinsRank == true ? .rank : .rankReversed
                    }
                } label: {
                    Image(systemName: "chevron.up")
                        .rotationEffect(Angle(degrees: sortCoinsRank ? 180 : 0), anchor: .center)
                }
            }
            
            Spacer()
            
            if(showPortfolio) {
                
                HStack(spacing: 4) {
                    Text("Holdings")
                        
                    Button {
                        withAnimation(.linear(duration: 1.5)) {
                            sortCoinsHoldings.toggle()
                            viewModel.sortOption = sortCoinsHoldings == true ? .holdings : .holdingsReversed
                        }
                    } label: {
                        Image(systemName: "chevron.up")
                            .rotationEffect(Angle(degrees: sortCoinsHoldings ? 180 : 0), anchor: .center)
                    }
                }
                .padding(.trailing)
            }
            
            Spacer()
            
            HStack(spacing: 0) {
                HStack(spacing: 4) {
                    Text("Price")
                    
                    Button {
                        withAnimation(.linear(duration: 1.0)) {
                            sortCoinsPrice.toggle()
                            viewModel.sortOption = sortCoinsPrice == true ? .price : .priceReversed
                        }
                    } label: {
                        Image(systemName: "chevron.up")
                            .rotationEffect(Angle(degrees: sortCoinsPrice ? 180 : 0), anchor: .center)
                    }
                }
                .padding(.trailing)
                
                
                Button {
                    withAnimation(.linear(duration: 1.5)) {
                        viewModel.reloadData()
                    }
                } label: {
                    Image(systemName: "goforward")
                }
                .rotationEffect(Angle(degrees: viewModel.isRefreshingList ? 360 : 0), anchor: .center)
            }
        }
        .font(.caption)
        .foregroundStyle(Color.theme.secondaryText)
    }
    
    private var coinsList: some View {
        List {
            ForEach(viewModel.coins) { coin in
                CoinRowView(showHoldings: $showPortfolio, coin: coin)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 15))
                    .onTapGesture {
                        segue(coin: coin)
                    }
            }
        }
        .listStyle(PlainListStyle())
    }
    
    private var portfolioCoinsList: some View {
        List {
            ForEach(viewModel.portfolioCoins) { coin in
                CoinRowView(showHoldings: $showPortfolio, coin: coin)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 15))
                    .onTapGesture {
                        segue(coin: coin)
                    }
            }
            .onDelete(perform: viewModel.deleteCoin)
        }
        .listStyle(PlainListStyle())
    }
    
    private func segue(coin: CoinModel) {
        selectedCoin = coin
        showCoinDetails.toggle()
    }
}


struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            HomeView()
                .navigationBarBackButtonHidden(true)
        }
        .environmentObject(dev.homeViewModel)
    }
}
