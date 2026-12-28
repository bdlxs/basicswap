# BasicSwap with BXL: beta, not audited

Unofficial version of [BasicSwap](https://github.com/basicswap/basicswap) 0.19.7 with BDLXS (BXL) added, to swap BXL and BTC
without a middleman. It is not made or endorsed by the BasicSwap authors: report problems here, not to them.

**No swap has ever been made with real coins using this version, and nobody outside the project has reviewed it.** Swaps, refunds, a
server outage and chain reorganisations pass on a closed test network. A defect can lose your coins for good.

- At most 0.0001 BTC per swap is advised. The program does not enforce it.
- Keep 30 confirmations for BXL: from block 10,100, up to half of the blocks are RandomX blocks, whose proof is not checked here.
- Never stop the program during a swap. Refunds are only made while it runs.
- BXL data comes from one server, `wss://bdl-pool.com/electrum`. If it is down, the program cannot see BXL.
- Linux x86_64 only. BXL swaps only against coins with scripts; only BTC has been tried.
- Check the law of your country before trading.

## Install
    sha256sum -c SHA256SUMS
    tar xf basicswap-bxl-*.tar.gz && cd basicswap-bxl-*/
    ./bxl/install.sh
    ~/bxl-swap/start.sh

Then open http://127.0.0.1:12700 log in with the web password and unlock the wallet with the wallet password. The first start downloads the Particl chain, used for messages between
traders: allow several hours. You do not need any PART.

## En français
Version **bêta, non officielle et sans audit** de BasicSwap, avec BXL. Aucun échange avec de vraies pièces n'a encore été fait. N'y mettez
que ce que vous acceptez de perdre : 0,0001 BTC par échange au plus est conseillé. Gardez 30 confirmations, et n'arrêtez jamais le programme
pendant un échange : les remboursements ne se font que s'il tourne. Mêmes commandes que ci-dessus.
