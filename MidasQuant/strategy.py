#!/usr/bin/env python3
"""
Fetch SPY, compute 20‑day BBands + 14/3 Stochastic,
run a simple “price > upper‑band AND %K < 20” backtest,
print summary & metrics, and dump a CSV.
"""

import os, datetime as dt
import pandas as pd
import yfinance as yf

def fetch_data(symbol="SPY", days=180):
    end   = dt.date.today()
    start = end - dt.timedelta(days=days)
    df = yf.download(symbol, start=start, end=end, progress=False)
    df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'},
              inplace=True)
    df.index.name = 'date'
    return df

def compute_indicators(df):
    # 20‑day Bollinger Bands
    w_bb = 20
    df['bb_mid'] = df['close'].rolling(w_bb).mean()
    df['bb_std'] = df['close'].rolling(w_bb).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']
    # 14/3 Stochastic %K/%D
    w_st = 14
    low14  = df['low'].rolling(w_st).min()
    high14 = df['high'].rolling(w_st).max()
    df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()
    return df

def backtest(df):
    df = df.copy()
    df['signal'] = 0

    # ALIGN the two series so pandas will compare row‑by‑row
    left, right   = df['close'].align(df['bb_upper'], axis=0, copy=False)
    k_vals, _     = df['stoch_k'].align(left,           axis=0, copy=False)

    cond = (left > right) & (k_vals < 20)
    df.loc[cond, 'signal'] = 1
    return df

def summary(df):
    last = df.dropna(subset=['bb_upper','stoch_k']).iloc[-1]
    print("=== LAST VALUES ===")
    print(f"Date:       {last.name.date()}")
    print(f"Close:      {last.close:.2f}")
    print(f"BB Upper:   {last.bb_upper:.2f}")
    print(f"Stoch %K:   {last.stoch_k:.1f}")
    print(f"Signal:     {int(last.signal)}\n")

    df2 = df.dropna(subset=['signal'])
    df2['returns'] = df2['close'].pct_change().fillna(0) * df2['signal'].shift(1).fillna(0)
    total_ret = (1 + df2['returns']).prod() - 1
    sharpe    = df2['returns'].mean() / df2['returns'].std() * (252**0.5)
    print("=== BACKTEST METRICS ===")
    print(f"Cumulative return: {total_ret*100:.2f}%")
    print(f"Sharpe ratio:      {sharpe:.2f}\n")

    # dump full history
    os.makedirs("data/output", exist_ok=True)
    df2.to_csv("data/output/backtest_results.csv", index_label="date")
    print(f"✅ Written data/output/backtest_results.csv")

if __name__ == "__main__":
    df = fetch_data(days=180)
    df = compute_indicators(df)
    df = backtest(df)
    summary(df)
