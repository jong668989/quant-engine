docker version
mkdir ~/MidasQuant
cd ~/MidasQuant
cat > backtest.py << 'EOF'
#!/usr/bin/env python3
print("Backtest ran!")
EOF

chmod +x backtest.py
cat > Dockerfile << 'EOF'
FROM python:3.10-slim
WORKDIR /app
COPY backtest.py .
CMD ["./backtest.py"]
EOF

docker build -t midasquant-demo .
docker run --rm midasquant-demo
mkdir data
docker run -v ~/MidasQuant/data:/data midasquant-demo
# 1. Enable the firewall
ufw allow ssh
ufw enable
# 2. (Optional) Disable password‑only SSH and force key auth
#    Edit SSH config:
nano /etc/ssh/sshd_config
#    Find or add these two lines:
PasswordAuthentication no
PermitRootLogin prohibit-password
#    Save (Ctrl+O, Enter) and exit (Ctrl+X), then restart SSH:
systemctl restart sshd
[200~systemctl restart sshd
~ufw allow OpenSSH           # allow SSH (port 22)
ufw default deny incoming   # block everything else
ufw default allow outgoing  # but allow all outbound
ufw --force enable          # turn the firewall on without confirmation
ufw status verbose
[200~apt update
apt install -y fail2ban
systemctl status fail2ban
systemctl enable --now fail2ban    # enable on boot and start immediately
systemctl status fail2ban
cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
numpy
ta-lib
alpaca-trade-api
matplotlib
EOF

cat > ~/MidasQuant/Dockerfile << 'EOF'
FROM python:3.10-slim

# 1) Set working directory
WORKDIR /app

# 2) Install system dependencies for ta-lib, then pip deps
RUN apt update && \
    apt install -y build-essential libta-lib0 libta-lib-dev && \
    pip install --upgrade pip

COPY requirements.txt .
RUN pip install -r requirements.txt

# 3) Copy your backtest script in
COPY backtest.py .

# 4) Default command
CMD ["python", "backtest.py"]
EOF

cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3

import pandas as pd
import talib as ta
import os

# 1. Load sample data
df = pd.read_csv('data/prices.csv', parse_dates=['date'], index_col='date')

# 2. Compute indicators
df['bb_upper'], df['bb_mid'], df['bb_lower'] = ta.BBANDS(df['close'], timeperiod=20)
df['stoch_k'], df['stoch_d'] = ta.STOCH(df['high'], df['low'], df['close'])

# 3. Simple summary
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f}, Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")

# 4. Export results
os.makedirs('data/output', exist_ok=True)
df.to_csv('data/output/backtest_results.csv')
EOF

mkdir -p ~/MidasQuant/data
cat > ~/MidasQuant/data/prices.csv << 'EOF'
date,open,high,low,close,volume
2025-01-01,100,105,99,104,100000
2025-01-02,104,110,103,108,110000
2025-01-03,108,112,107,110,120000
2025-01-04,110,115,109,114,130000
2025-01-05,114,118,113,117,140000
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
numpy
pandas_ta
alpaca-trade-api
matplotlib
EOF

cat > ~/MidasQuant/Dockerfile << 'EOF'
FROM python:3.10-slim
WORKDIR /app

# 1) Upgrade pip and install Python-only packages
RUN pip install --upgrade pip
COPY requirements.txt .
RUN pip install -r requirements.txt

# 2) Copy your backtest script
COPY backtest.py .

# 3) Run your script
CMD ["python", "backtest.py"]
EOF

nano ~/MidasQuant/backtest.py
cat ~/MidasQuant/requirements.txt
cat ~/MidasQuant/Dockerfile
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm   -v ~/MidasQuant/data:/app/data   midasquant-backtest
Last close: 117.00
BB Upper: 117.xx, Stoch %K: xx.x
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
ls ~/MidasQuant/data/output
cat ~/MidasQuant/data/output/backtest_results.csv
cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
numpy==1.23.5
pandas_ta
alpaca-trade-api
matplotlib
EOF

cat > ~/MidasQuant/Dockerfile << 'EOF'
FROM python:3.10-slim
WORKDIR /app

# Upgrade pip & install Python deps
RUN pip install --upgrade pip
COPY requirements.txt .
RUN pip install -r requirements.txt

# Create the data/output folder
RUN mkdir -p data/output

COPY backtest.py .
CMD ["python", "backtest.py"]
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm   -v ~/MidasQuant/data:/app/data   midasquant-backtest
nano ~/MidasQuant/backtest.py
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
nano ~/MidasQuant/backtest.py
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
nano ~/MidasQuant/backtest.py
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
nano ~/MidasQuant/backtest.py
scp /path/to/your/full_prices.csv root@YOUR_DROPLET_IP:~/MidasQuant/data/prices.csv
~/MidasQuant/
├── Dockerfile
├── requirements.txt
├── backtest.py
└── data/
pandas
numpy==1.23.5
pandas_ta
alpaca-trade-api
matplotlib
cd ~/MidasQuant
nano data/prices.csv
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import pandas as pd
import os

# 1) Load your full-price history
df = pd.read_csv('data/prices.csv', parse_dates=['date'], index_col='date')

# 2) Compute Bollinger Bands (20-day)
window_bb = 20
df['bb_mid'] = df['close'].rolling(window=window_bb).mean()
df['bb_std'] = df['close'].rolling(window=window_bb).std()
df['bb_upper'] = df['bb_mid'] + 2 * df['bb_std']
df['bb_lower'] = df['bb_mid'] - 2 * df['bb_std']

# 3) Compute StochRSI-like Stochastic (14-day %K and 3-day %D)
window_stoch = 14
low14  = df['low'].rolling(window=window_stoch).min()
high14 = df['high'].rolling(window=window_stoch).max()
df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
df['stoch_d'] = df['stoch_k'].rolling(window=3).mean()

# 4) Print basic summary (last available)
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f}, Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")

# 5) Write full results to CSV
os.makedirs('data/output', exist_ok=True)
df.to_csv('data/output/backtest_results.csv')
print("✅ Results written to data/output/backtest_results.csv")
EOF

cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
matplotlib
numpy==1.23.5
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
~/MidasQuant/data/output/backtest_results.csv
ls -l ~/MidasQuant/data/output
cat ~/MidasQuant/data/output/backtest_results.csv
tail -n +21 data/output/backtest_results.csv | head -n 5
cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
numpy==1.23.5
matplotlib
yfinance
EOF

cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os
import pandas as pd
import numpy as np
import datetime as dt

# 1) Ensure data folder
os.makedirs('data', exist_ok=True)
csv_path = 'data/prices.csv'

# 2) Download if missing via yfinance
if not os.path.exists(csv_path):
    import yfinance as yf
    print("⬇️  Downloading SPY data…")
    end = dt.date.today()
    start = end - dt.timedelta(days=365)
    df = yf.download("SPY", start=start, end=end, progress=False)
    df = df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'})
    df.index.name = 'date'
    df.to_csv(csv_path)
    print(f"✅ Downloaded {len(df)} rows to {csv_path}")
else:
    df = pd.read_csv(csv_path, parse_dates=['date'], index_col='date')

# 3) Bollinger Bands (20‑day)
window_bb = 20
df['bb_mid']   = df['close'].rolling(window_bb).mean()
df['bb_std']   = df['close'].rolling(window_bb).std()
df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']

# 4) Stochastic %K (14d) & %D (3d)
window_stoch = 14
low14  = df['low'].rolling(window_stoch).min()
high14 = df['high'].rolling(window_stoch).max()
df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
df['stoch_d'] = df['stoch_k'].rolling(window=3).mean()

# 5) Summary & write out
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f}, Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")
os.makedirs('data/output', exist_ok=True)
out = 'data/output/backtest_results.csv'
df.to_csv(out)
print(f"✅ Results written to {out}")
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest . && docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
tail -n +21 data/output/backtest_results.csv | head -n 5
wc -l ~/MidasQuant/data/output/backtest_results.csv
tail -n 10 ~/MidasQuant/data/output/backtest_results.csv
sed -n '21,25p' ~/MidasQuant/data/output/backtest_results.csv
cd ~/MidasQuant
cat > tickers.txt << 'EOF'
AAPL
MSFT
GOOG
AMZN
SPY
EOF

docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os, datetime as dt
import pandas as pd
import numpy as np
import yfinance as yf

# 1) Load tickers
with open('tickers.txt') as f:
    tickers = [t.strip() for t in f if t.strip()]

results = []

for sym in tickers:
    # 2) Download past year (or load your CSV)
    end   = dt.date.today()
    start = end - dt.timedelta(days=365)
    df = yf.download(sym, start=start, end=end, progress=False)
    df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'}, inplace=True)
    df.index.name = 'date'
    
    # 3) Compute BB20
    df['bb_mid']   = df['close'].rolling(20).mean()
    df['bb_std']   = df['close'].rolling(20).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']
    
    # 4) Compute Stoch14 %K and %D(3)
    low14  = df['low'].rolling(14).min()
    high14 = df['high'].rolling(14).max()
    df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()
    
    # 5) (Stub) Your entry/exit logic goes here
    # e.g. signal = (df['close'] > df['bb_upper']) & (df['stoch_k'] < 20)
    df['signal'] = 0  # write your real rule instead
    
    # Tag symbol and collect
    df = df.reset_index()
    df['symbol'] = sym
    results.append(df[['symbol','date','open','high','low','close','volume',
                       'bb_upper','bb_lower','stoch_k','stoch_d','signal']])

# 6) Concatenate and write one CSV
all_df = pd.concat(results, ignore_index=True)
os.makedirs('data/output', exist_ok=True)
all_df.to_csv('data/output/all_backtests.csv', index=False)
print(f"✅ Wrote {len(all_df)} rows to data/output/all_backtests.csv")
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cd ~/MidasQuant
cat > tickers.txt << 'EOF'
AAPL
MSFT
GOOG
AMZN
SPY
EOF

docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cd ~/MidasQuant
nano backtest.py
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cd ~/MidasQuant
nano backtest.py
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os, datetime as dt
import pandas as pd
import numpy as np
import yfinance as yf

# 1) Load your tickers
with open('tickers.txt') as f:
    tickers = [t.strip() for t in f if t.strip()]

results = []

for sym in tickers:
    # 2) Download history
    end   = dt.date.today()
    start = end - dt.timedelta(days=365)
    df = yf.download(sym, start=start, end=end, progress=False)
    df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'},
              inplace=True)
    df.index.name = 'date'

    # 3) Bollinger Bands (20)
    df['bb_mid']   = df['close'].rolling(20).mean()
    df['bb_std']   = df['close'].rolling(20).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']

    # 4) Stochastic %K (14) & %D (3)
    low14  = df['low'].rolling(14).min()
    high14 = df['high'].rolling(14).max()
    df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()

    # 5) Entry/exit logic
    df['month']      = df.index.to_period('M')
    monthly_high     = df.groupby('month')['high'].transform('max')
    df['stoch_prev'] = df['stoch_k'].shift(1)
    setup = (
        (df['close'] > monthly_high.shift(1)) &
        (df['stoch_prev'] < 20) &
        (df['stoch_k'] >= 20)
    )
    df['weekday']     = df.index.weekday
    weekly_signal     = setup & (df['weekday'] == 4)
    df['position']    = weekly_signal.cumsum().clip(upper=20) * 0.05

    df['tr']          = df[['high','low','close']].apply(
        lambda r: max(r['high']-r['low'],
                      abs(r['high']-r['close']),
                      abs(r['low']-r['close'])),
        axis=1
    )
    df['atr']         = df['tr'].rolling(14).mean()
    df['trail_stop']  = df['close'] - 3*df['atr']

    df['signal'] = 0
    df.loc[weekly_signal,               'signal'] = 1
    df.loc[df['close'] < df['trail_stop'], 'signal'] = -1

    # 6) Collect
    df = df.reset_index()
    df['symbol'] = sym
    results.append(df[['symbol','date','open','high','low','close','volume',
                       'bb_upper','bb_lower','stoch_k','stoch_d','position','signal']])

# 7) Write out
all_df = pd.concat(results, ignore_index=True)
os.makedirs('data/output', exist_ok=True)
all_df.to_csv('data/output/all_backtests.csv', index=False)
print(f"✅ Wrote {len(all_df)} rows to data/output/all_backtests.csv")
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
~/MidasQuant/
├── backtest.py
├── tickers.txt
└── data/
mkdir -p ~/MidasQuant
cat > ~/MidasQuant/tickers.txt << 'EOF'
AAPL
MSFT
GOOG
AMZN
SPY
EOF

cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os, datetime as dt
import pandas as pd
import numpy as np
import yfinance as yf

# Load tickers
with open('tickers.txt') as f:
    tickers = [t.strip() for t in f if t.strip()]

results = []

for sym in tickers:
    # Download 1 year of data
    end = dt.date.today()
    start = end - dt.timedelta(days=365)
    df = yf.download(sym, start=start, end=end, progress=False)
    df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'}, inplace=True)
    df.index.name = 'date'

    # BB20
    df['bb_mid']   = df['close'].rolling(20).mean()
    df['bb_std']   = df['close'].rolling(20).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']

    # Stoch14 %K & %D3
    low14  = df['low'].rolling(14).min()
    high14 = df['high'].rolling(14).max()
    df['stoch_k'] = (df['close'] - low14)/(high14 - low14)*100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()

    # Entry/exit logic
    df['month']      = df.index.to_period('M')
    monthly_high     = df.groupby('month')['high'].transform('max')
    df['stoch_prev'] = df['stoch_k'].shift(1)
    setup = (
        (df['close'] > monthly_high.shift(1)) &
        (df['stoch_prev'] < 20) &
        (df['stoch_k'] >= 20)
    )
    df['weekday'] = df.index.weekday
    weekly_signal = setup & (df['weekday'] == 4)
    df['position'] = weekly_signal.cumsum().clip(upper=20) * 0.05

    tr = df[['high','low','close']].apply(lambda r: max(r['high']-r['low'], abs(r['high']-r['close']), abs(r['low']-r['close'])), axis=1)
    df['atr']        = tr.rolling(14).mean()
    df['trail_stop'] = df['close'] - 3*df['atr']

    df['signal'] = 0
    df.loc[weekly_signal,           'signal'] = 1
    df.loc[df['close'] < df['trail_stop'], 'signal'] = -1

    # Collect
    df = df.reset_index()
    df['symbol'] = sym
    results.append(df[['symbol','date','open','high','low','close','volume','bb_upper','bb_lower','stoch_k','stoch_d','position','signal']])

# Write out
all_df = pd.concat(results, ignore_index=True)
os.makedirs('data/output', exist_ok=True)
all_df.to_csv('data/output/all_backtests.csv', index=False)
print(f"✅ Wrote {len(all_df)} rows to data/output/all_backtests.csv")
EOF

sudo apt update && sudo apt install -y python3-pip
pip3 install --upgrade pip pandas yfinance numpy
cd ~/MidasQuant
python3 backtest.py
cd ~/MidasQuant
python3 backtest.py
cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os
import pandas as pd

# 1️⃣ Load your price history
csv_path = 'data/prices.csv'
df = pd.read_csv(csv_path, parse_dates=['date'], index_col='date')

# 2️⃣ Compute Bollinger Bands (20d)
window_bb = 20
df['bb_mid']   = df['close'].rolling(window_bb).mean()
df['bb_std']   = df['close'].rolling(window_bb).std()
df['bb_upper'] = df['bb_mid'] + 2 * df['bb_std']
df['bb_lower'] = df['bb_mid'] - 2 * df['bb_std']

# 3️⃣ Compute StochRSI‑style Stochastic (14d %K, 3d %D)
window_stoch = 14
low14  = df['low'].rolling(window_stoch).min()
high14 = df['high'].rolling(window_stoch).max()
df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
df['stoch_d'] = df['stoch_k'].rolling(3).mean()

# 4️⃣ Build a “monthly high” column aligned to each row
df['month']       = df.index.to_period('M')
df['monthly_high']= df.groupby('month')['high'].transform('max')

# 5️⃣ Simple entry signal example
#    Buy when price crosses above last month’s high and Stoch %K just turned >=20
df['stoch_prev'] = df['stoch_k'].shift(1)
buy = (
    (df['close'] > df['monthly_high'].shift(1)) &
    (df['stoch_prev'] < 20) &
    (df['stoch_k']    >= 20)
)
df['signal'] = 0
df.loc[buy, 'signal'] = 1

# 6️⃣ Print a quick summary & write results
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f},  Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")
os.makedirs('data/output', exist_ok=True)
df.to_csv('data/output/backtest_results.csv')
print("✅ Wrote data/output/backtest_results.csv")
EOF

pip3 install --upgrade pip pandas yfinance
python3 backtest.py
cat > ~/MidasQuant/backtest.py << 'EOF'
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf

# 1) Ensure data folder & path
os.makedirs('data', exist_ok=True)
csv_path = 'data/prices.csv'

# 2) Download last 60 trading days if missing
if not os.path.exists(csv_path):
    print("🟢 Downloading SPY price history…")
    end = dt.date.today()
    start = end - dt.timedelta(days=90)
    df = yf.download("SPY", start=start, end=end, progress=False)
    df.rename(columns={'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'}, inplace=True)
    df.index.name = 'date'
    df.to_csv(csv_path)
    print(f"✅ Wrote {len(df)} rows to {csv_path}")
else:
    df = pd.read_csv(csv_path, parse_dates=['date'], index_col='date')

# 3) Bollinger Bands (20-day)
window_bb = 20
df['bb_mid']   = df['close'].rolling(window=window_bb).mean()
df['bb_std']   = df['close'].rolling(window=window_bb).std()
df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']

# 4) StochRSI‑style Stochastic (14d %K, 3d %D)
window_stoch = 14
low14  = df['low'].rolling(window_stoch).min()
high14 = df['high'].rolling(window_stoch).max()
df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
df['stoch_d'] = df['stoch_k'].rolling(3).mean()

# 5) Print summary & write out
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f}, Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")
os.makedirs('data/output', exist_ok=True)
df.to_csv('data/output/backtest_results.csv')
print("✅ Results written to data/output/backtest_results.csv")
EOF

chmod +x ~/MidasQuant/backtest.py
cat > ~/MidasQuant/Dockerfile << 'EOF'
FROM python:3.10-slim
WORKDIR /app

# 1) Install only Python deps
COPY requirements.txt .
RUN pip install --upgrade pip
RUN pip install -r requirements.txt

# 2) Copy the backtest script
COPY backtest.py .

CMD ["python", "backtest.py"]
EOF

cat ~/MidasQuant/requirements.txt
~cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
yfinance
EOF

cat ~/MidasQuant/requirements.txt
cat > ~/MidasQuant/requirements.txt << 'EOF'
pandas
yfinance
EOF

cat ~/MidasQuant/requirements.txt
cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v ~/MidasQuant/data:/app/data midasquant-backtest
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf
# 1) Ensure data folder & set path
os.makedirs("data", exist_ok=True)
csv_path = "data/prices.csv"
# 2) Download last 90 calendar‑day history of SPY if missing
if not os.path.exists(csv_path):
else:
# 3) Bollinger Bands (20‑day)
window_bb = 20
df["bb_mid"]   = df["close"].rolling(window_bb).mean()
df["bb_std"]   = df["close"].rolling(window_bb).std()
df["bb_upper"] = df["bb_mid"] + 2 * df["bb_std"]
df["bb_lower"] = df["bb_mid"] - 2 * df["bb_std"]
# 4) StochRSI‑style Stochastic (14d %K, 3d %D)
window_stoch = 14
low14  = df["low"].rolling(window_stoch).min()
high14 = df["high"].rolling(window_stoch).max()
df["stoch_k"] = (df["close"] - low14) / (high14 - low14) * 100
df["stoch_d"] = df["stoch_k"].rolling(3).mean()
# 5) Print summary & write out the last line
os.makedirs("data/output", exist_ok=True)
out = "data/output/backtest_results.csv"
print(f"Last close: {df['close'].iloc[-1]:.2f}")
print(f"BB Upper: {df['bb_upper'].iloc[-1]:.2f}, Stoch %K: {df['stoch_k'].iloc[-1]:.1f}")
df.to_csv(out)
print(f"✅ Results written to {out}")
chmod +x ~/MidasQuant/backtest.py
pandas
yfinance
FROM python:3.10-slim
WORKDIR /app
# 1) Install only Python deps
COPY requirements.txt .
RUN pip install --upgrade pip  && pip install -r requirements.txt
# 2) Copy backtest script
COPY backtest.py .
# 3) Run it
CMD ["python", "backtest.py"]
cd ~/MidasQuant
cat > requirements.txt << 'EOF'
pandas
yfinance
EOF

cd ~/MidasQuant
cat > Dockerfile << 'EOF'
FROM python:3.10-slim
WORKDIR /app

# 1) Install only Python deps
COPY requirements.txt .
RUN pip install --upgrade pip \
 && pip install -r requirements.txt

# 2) Copy the backtest script
COPY backtest.py .

# 3) Run it
CMD ["python", "backtest.py"]
EOF

cd ~/MidasQuant
docker build -t midasquant-backtest .
docker run --rm -v "$(pwd)/data:/app/data" midasquant-backtest
# show the first few lines:
head -n 20 data/output/backtest_results.csv
# Show row 25–30 so you can see real indicator values
tail -n +25 data/output/backtest_results.csv | head -n 6
cd ~/MidasQuant
wc -l data/output/backtest_results.csv
ssh root@YOUR_DROPLET_IP
# make a clean place
rm -rf ~/MidasQuant && mkdir -p ~/MidasQuant/data/output
cd ~/MidasQuant
ssh root@YOUR_DROPLET_IP
# make a clean place
rm -rf ~/MidasQuant && mkdir -p ~/MidasQuant/data/output
cd ~/MidasQuant
#!/usr/bin/env python3
# strategy.py
import datetime as dt
import pandas as pd
import yfinance as yf
def fetch_data(symbol="SPY", days=90):
def compute_indicators(df):
def backtest(df):
def summary(df):
if __name__ == "__main__":;     print("Fetching data…")
~~nano ~/strategy.py
nano ~/strategy.py
chmod +x ~/strategy.py
pip3 install --upgrade pandas yfinance
cd ~
./strategy.py
nano ~/strategy.py
cd ~
./strategy.py
cat > ~/strategy.py << 'EOF'
#!/usr/bin/env python3

import pandas as pd
import datetime as dt
import yfinance as yf
import os

def fetch_data(symbol="SPY", days=180):
    """Download the last `days` of daily OHLCV from Yahoo Finance."""
    end = dt.date.today()
    start = end - dt.timedelta(days=days)
    df = yf.download(symbol, start=start, end=end, progress=False)
    df.rename(columns={
        'Open':'open','High':'high','Low':'low',
        'Close':'close','Volume':'volume'
    }, inplace=True)
    df.index.name = 'date'
    return df

def compute_indicators(df):
    """Compute 20­-day BBands & 14­/3 Stochastic."""
    # Bollinger Bands
    w_bb = 20
    df['bb_mid']   = df['close'].rolling(w_bb).mean()
    df['bb_std']   = df['close'].rolling(w_bb).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']

    # Stochastic %K (14) and %D (3)
    w_st = 14
    low14  = df['low'].rolling(w_st).min()
    high14 = df['high'].rolling(w_st).max()
    df['stoch_k'] = (df['close'] - low14) / (high14 - low14) * 100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()

    return df

def backtest(df):
    """Simple BB crossover + stoch filter example."""
    df['signal'] = 0
    long_cond = (df['close'] > df['bb_upper']) & (df['stoch_k'] < 20)
    df.loc[long_cond, 'signal'] = 1
    return df

def summary(df):
    last = df.dropna(subset=['bb_upper','stoch_k']).iloc[-1]
    print("=== LAST VALUES ===")
    print(f"Date:      {last.name.date()}")
    print(f"Close:     {last.close:.2f}")
    print(f"BB Upper:  {last.bb_upper:.2f}")
    print(f"Stoch %K:  {last.stoch_k:.1f}")
    print(f"Signal:    {int(last.signal)}")
    print("\n=== BACKTEST ===")
    # compute returns & metrics
    df = df.dropna(subset=['signal'])
    df['returns'] = df['close'].pct_change().fillna(0) * df['signal'].shift(1)
    total_ret = (1 + df['returns']).prod() - 1
    sharpe    = df['returns'].mean() / df['returns'].std() * (252**0.5)
    print(f"Cumulative return: {total_ret*100: .2f}%")
    print(f"Sharpe ratio:     {sharpe:.2f}")

if __name__ == "__main__":
    # 1) Get data
    df = fetch_data(days=180)

    # 2) Compute indicators
    df = compute_indicators(df)

    # 3) Drop rows where indicators aren’t ready
    df = df.dropna(subset=['bb_upper','stoch_k','stoch_d'])

    # 4) Backtest & print summary
    df = backtest(df)
    summary(df)

    # 5) Export full history
    os.makedirs("data/output", exist_ok=True)
    df.to_csv("data/output/backtest_results.csv")
    print("\n✅ Results written to data/output/backtest_results.csv")
EOF

chmod +x ~/strategy.py
~/strategy.py
chmod +x ~/strategy.py
~/strategy.py
cat > ~/strategy.py << 'EOF'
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
    last = df.dropna(subset=['bb_upper', 'stoch_k', 'stoch_d']).iloc[-1]
    print("=== LAST VALUES ===")
    print(f"Date:      {last.name.date()}")
    print(f"Close:     {last.close:.2f}")
    print(f"BB Upper:  {last.bb_upper:.2f}")
    print(f"Stoch %K:  {last.stoch_k:.1f}")
    print(f"Signal:    {int(last.signal)}")
    print("\n=== BACKTEST METRICS ===")
    df2 = df.dropna(subset=['signal'])
    # returns only when in position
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

    # 3) Clean up
    df = df.dropna(subset=['bb_upper', 'stoch_k', 'stoch_d'])

    # 4) Backtest + summary
    df = backtest(df)
    summary(df)

    # 5) Save full history
    os.makedirs("data/output", exist_ok=True)
    df.to_csv("data/output/backtest_results.csv")
    print("\n✅ Written → data/output/backtest_results.csv")
EOF

chmod +x ~/strategy.py
~/strategy.py
cat > ~/strategy.py << 'EOF'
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
EOF

chmod +x ~/strategy.py
~/strategy.py
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf
def fetch_data(symbol="SPY", days=180):
def compute_indicators(df):
def backtest(df):
def summary(df):
if __name__ == "__main__":
    df = fetch_data(days=180)
cd ~/MidasQuant
mkdir -p data/output
cat > strategy.py << 'EOF'
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf

def fetch_data(symbol="SPY", days=180):
    end = dt.date.today()
    start = end - dt.timedelta(days=days)
    df = yf.download(symbol, start=start, end=end, progress=False)
    df.rename(columns={
        'Open':'open','High':'high','Low':'low','Close':'close','Volume':'volume'
    }, inplace=True)
    df.index.name = 'date'
    return df

def compute_indicators(df):
    w_bb = 20
    df['bb_mid']   = df['close'].rolling(w_bb).mean()
    df['bb_std']   = df['close'].rolling(w_bb).std()
    df['bb_upper'] = df['bb_mid'] + 2*df['bb_std']
    df['bb_lower'] = df['bb_mid'] - 2*df['bb_std']
    w_st = 14
    low14  = df['low'].rolling(w_st).min()
    high14 = df['high'].rolling(w_st).max()
    df['stoch_k'] = (df['close'] - low14)/(high14 - low14)*100
    df['stoch_d'] = df['stoch_k'].rolling(3).mean()
    return df

def backtest(df):
    df = df.copy()
    df['signal'] = 0
    cond = (df['close'] > df['bb_upper']) & (df['stoch_k'] < 20)
    df.loc[cond, 'signal'] = 1
    return df

def summary(df):
    df2 = df.dropna(subset=['bb_upper','stoch_k'])
    last = df2.iloc[-1]
    print("\n=== LAST VALUES ===")
    print(f"Date:     {last.name.date()}")
    print(f"Close:    {last.close:.2f}")
    print(f"BB Upper: {last.bb_upper:.2f}")
    print(f"StochK:   {last.stoch_k:.1f}")
    print(f"Signal:   {int(last.signal)}")
    df2['returns'] = df2['close'].pct_change().fillna(0) * df2['signal'].shift(1).fillna(0)
    total_ret = df2['returns'].add(1).prod() - 1
    sharpe = df2['returns'].mean() / df2['returns'].std() * (252**0.5)
    print("\n=== BACKTEST METRICS ===")
    print(f"Cum return: {total_ret*100:.2f}%")
    print(f"Sharpe:     {sharpe:.2f}")
    os.makedirs("data/output", exist_ok=True)
    df2.to_csv("data/output/backtest_results.csv")
    print("\n✅ Written data/output/backtest_results.csv")

if __name__ == "__main__":
    df = fetch_data(days=180)
    df = compute_indicators(df)
    df = backtest(df)
    summary(df)
EOF

pip3 install --upgrade pandas yfinance
chmod +x strategy.py
python3 strategy.py
cd ~/MidasQuant
chmod +x strategy.py     # make it executable
./strategy.py            # or: python3 strategy.py
#!/usr/bin/env python3
"""
Fetch SPY, compute 20‑day Bollinger Bands + 14/3 Stochastic,
run a simple “price > upper‑band AND %K < 20” backtest,
print summary & metrics, and dump a CSV.
"""
import datetime as dt
import os
import pandas as pd
import yfinance as yf
def fetch_data(symbol="SPY", days=180):
def compute_indicators(df):
def backtest(df):
def summary(df):
if __name__ == "__main__":;     df = fetch_data(days=180)
mkdir -p ~/MidasQuant
cd ~/MidasQuant
cat << 'EOF' > strategy.py
#!/usr/bin/env python3
"""
Fetch SPY, compute 20‑day Bollinger Bands + 14/3 Stochastic,
run a simple “price > upper‑band AND %K < 20” backtest,
print summary & metrics, and dump a CSV.
"""

import datetime as dt
import os
import pandas as pd
import yfinance as yf

def fetch_data(symbol="SPY", days=180):
    end = dt.date.today()
    start = end - dt.timedelta(days=days)
    df = yf.download(symbol, start=start, end=end, progress=False)
    df.rename(
        columns={"Open": "open", "High": "high", "Low": "low", "Close": "close", "Volume": "volume"},
        inplace=True,
    )
    df.index.name = "date"
    return df

def compute_indicators(df):
    # 1) Bollinger Bands (20-day)
    w_bb = 20
    df["bb_mid"]   = df["close"].rolling(w_bb).mean()
    df["bb_std"]   = df["close"].rolling(w_bb).std()
    df["bb_upper"] = df["bb_mid"] + 2 * df["bb_std"]
    df["bb_lower"] = df["bb_mid"] - 2 * df["bb_std"]
    # 2) Stochastic %K (14-day) and %D (3-day)
    w_st = 14
    low14  = df["low"].rolling(w_st).min()
    high14 = df["high"].rolling(w_st).max()
    df["stoch_k"] = (df["close"] - low14) / (high14 - low14) * 100
    df["stoch_d"] = df["stoch_k"].rolling(3).mean()
    return df

def backtest(df):
    df = df.copy()
    df["signal"] = 0
    cond = (df["close"] > df["bb_upper"]) & (df["stoch_k"] < 20)
    df.loc[cond, "signal"] = 1
    return df

def summary(df):
    last = df.dropna(subset=["bb_upper", "stoch_k"]).iloc[-1]
    print("=== LAST VALUES ===")
    print(f"Date:      {last.name.date()}")
    print(f"Close:     {last.close:.2f}")
    print(f"BB Upper:  {last.bb_upper:.2f}")
    print(f"Stoch %K:  {last.stoch_k:.1f}")
    print(f"Signal:    {int(last.signal)}\n")
    print("=== BACKTEST METRICS ===")
    df2 = df.dropna(subset=["signal"])
    df2["returns"] = df2["close"].pct_change().fillna(0) * df2["signal"].shift(1).fillna(0)
    total_ret = (1 + df2["returns"]).prod() - 1
    sharpe    = df2["returns"].mean() / df2["returns"].std() * (252**0.5)
    print(f"Cumulative return: {total_ret*100:.2f}%")
    print(f"Sharpe ratio:      {sharpe:.2f}")
    os.makedirs("data/output", exist_ok=True)
    df.to_csv("data/output/backtest_results.csv")
    print("\n✅ Written data/output/backtest_results.csv")

if __name__ == "__main__":
    df = fetch_data(days=180)
    df = compute_indicators(df)
    df = backtest(df)
    summary(df)
EOF

chmod +x strategy.py
pip3 install --upgrade pandas yfinance
./strategy.py
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf
def fetch_data(symbol="SPY", days=180):
def compute_indicators(df):
def backtest(df):
def summary(df):
if __name__ == "__main__":
    df = fetch_data(days=180)
#!/usr/bin/env python3
import os
import datetime as dt
import pandas as pd
import yfinance as yf
def fetch_data(symbol="SPY", days=180):
def compute_indicators(df):
def backtest(df):
def summary(df):
if __name__ == "__main__":
    df = fetch_data(days=180)
cd ~/MidasQuant
nano strategy.py
chmod +x ~/MidasQuant/strategy.py
cd ~/MidasQuant
./strategy.py
python3 strategy.py
nano ~/MidasQuant/strategy.py
chmod +x ~/MidasQuant/strategy.py
python3 ~/MidasQuant/strategy.py
https://github.com/jong668989/quant-engine
git clone https://github.com/jong668989/quant-engine.git
# 1. Point your local folder at the new GitHub repo
git init
git add .
git commit -m "Initial import of quant-engine code"
# 2. Add the new GitHub URL as “origin” and push
git remote add origin https://github.com/jong668989/quant-engine.git
git branch -M main
git push -u origin main
git config --global user.name "Jong Ming"
git config --global user.email "jongmingyew@gmail.com"
[200~git add .
git add .
git commit -m "Initial import of quant-engine code"
git branch -M main
git push -u origin main
