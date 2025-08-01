#!/usr/bin/env python3
"""
Fetch SPY for the past N days, compute 20‑day Bollinger Bands
and 14‑day Stochastic %K/%D, run a simple BB‑crossover + stoch
filter backtest, print a summary, and dump the full history.
"""

import os
import datetime as dt
import pandas as pd
import yfinance as yf

def fetch_data(symbol="SPY", days=180):
    end = dt.date.today()
    start = end - dt.timedelta(days=days)
    df = yf.download(symbol, start=start, end=end, progress=False)
    df.rename(columns={
        'Open': 'open', 'High': 'high', 'Low': 'low',
        'Close': 'close', 'Volume': 'volume'
    }, inplace=True)
    df.index.name = 'date'
    return df

def compute_indicators(df):
    # 20‑day Bollinger Bands
    w_bb = 20
    df['bb_mid'] = df['close'].rolling(w_bb).mean()
    df['bb_std'] = df['close'].rolling(w_bb).std()
    df['bb_upper'] = df['bb_mid'] + 2 * df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2 * df['bb_std']

    # 14‑day Stochastic %K and 3‑day %D
    w_st = 14
    low14 = df['low'].rolling(w_st).min()
    high14 = df['high'].rolling(w_st).max()
    df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()
    return df

def backtest(df):
    # simple entry: close > BB upper AND %K < 20
    df['signal'] = 0
    cond = (df['close'] > df['bb_upper']) & (df['stoch_k'] < 20)
    df.loc[cond, 'signal'] = 1
    return df

def summary(df):
    last = df.dropna(subset=['bb_upper','stoch_k','stoch_d']).iloc[-1]
    print("=== LAST VALUES ===")
    print(f"Date:      {last.name.date()}")
    print(f"Close:     {last.close:.2f}")
    print(f"BB Upper:  {last.bb_upper:.2f}")
    print(f"Stoch %K:  {last.stoch_k:.1f}")
    print(f"Signal:    {int(last.signal)}")
    print("\n=== BACKTEST METRICS ===")
    df2 = df.dropna(subset=['signal'])
    df2['returns'] = df2['close'].pct_change().fillna(0) * df2['signal'].shift(1)
    total_ret = (1 + df2['returns']).prod() - 1
    sharpe = df2['returns'].mean() / df2['returns'].std() * (252**0.5)
    print(f"Cumulative return: {total_ret*100: .2f}%")
    print(f"Sharpe ratio:      {sharpe: .2f}")

if __name__ == "__main__":
    # 1) Fetch
    df = fetch_data(days=180)

    # 2) Indicators
    df = compute_indicators(df)

    # 3) Drop incomplete rows
    df = df.dropna(subset=['bb_upper','stoch_k','stoch_d'])

    # 4) Backtest + summary
    df = backtest(df)
    summary(df)

    # 5) Save full history
    os.makedirs("data/output", exist_ok=True)
    df.to_csv("data/output/backtest_results.csv")
    print("\n✅ Written → data/output/backtest_results.csv")
