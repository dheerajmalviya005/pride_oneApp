import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ChatCardType { text, typing, menu }

class MarketMenuOption {
  final String title;
  final String? description;
  final List<MarketMenuOption> children;

  const MarketMenuOption({
    required this.title,
    this.description,
    this.children = const [],
  });

  bool get hasChildren => children.isNotEmpty;
}

class ChatMessage {
  final String id;
  final String role; // user | bot
  final String text;
  final String time;
  final ChatCardType cardType;
  final String? menuTitle;
  final List<MarketMenuOption> menuOptions;

  ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.time,
    this.cardType = ChatCardType.text,
    this.menuTitle,
    this.menuOptions = const [],
  });
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<ChatMessage> _messages = [];
  Timer? _replyTimer;

  bool _conversationStarted = false;

  late final List<MarketMenuOption> _mainMenu;
  late final List<MarketMenuOption> _previewMainMenu;
  static const String _returnToMainMenu = "Return to Main Menu";
  static const String _downloadResearchReport = "Download Research Report";

  @override
  void initState() {
    super.initState();
    _mainMenu = _buildMarketTree();

    _previewMainMenu = [
      _mainMenu.firstWhere((e) => e.title == "Primary Market"),
      _mainMenu.firstWhere((e) => e.title == "Secondary Market"),
      const MarketMenuOption(title: "See All Options"),
    ];
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<MarketMenuOption> _buildMarketTree() {
    return [
      MarketMenuOption(
        title: "Primary Market",
        description:
            "The Primary Market is where companies issue shares to the public for the first time.",
        children: const [
          MarketMenuOption(
            title: "IPO",
            description:
                "Initial Public Offering means a company offers its shares to the public for the first time.",
            children: [
              MarketMenuOption(
                title: "IPO Examples",
                description:
                    "Popular IPO examples include Zomato IPO 2021, LIC IPO 2022, and Paytm IPO 2021.",
              ),
              MarketMenuOption(
                title: "IPO Key Players",
                description:
                    "Important IPO participants are SEBI, Lead Manager, Registrar, and Underwriter.",
              ),
              MarketMenuOption(
                title: "IPO Process",
                description:
                    "IPO process usually includes Draft Red Herring Prospectus, SEBI Approval, Roadshow, Price Band, Subscription, Allotment, and Listing.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "FPO",
            description:
                "Follow-on Public Offering is a fresh issue of shares by an already listed company.",
            children: [
              MarketMenuOption(
                title: "Dilutive FPO",
                description:
                    "Dilutive FPO increases the number of outstanding shares and may reduce existing ownership percentage.",
              ),
              MarketMenuOption(
                title: "Non-Dilutive FPO",
                description:
                    "Non-Dilutive FPO is when existing shareholders sell their shares to the public.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Rights Issue",
            description:
                "Rights Issue allows existing shareholders to buy new shares at a discount.",
            children: [
              MarketMenuOption(
                title: "Rights Ratio Example",
                description:
                    "A 1:5 rights issue means one new share is offered for every five shares already held.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Bonus Issue",
            description:
                "Bonus Issue gives free shares to existing shareholders from reserves and surplus.",
          ),
          MarketMenuOption(
            title: "Private Placement",
            description:
                "Private Placement means shares are sold directly to selected investors.",
            children: [
              MarketMenuOption(
                title: "QIP",
                description:
                    "Qualified Institutional Placement is a method where a listed company raises funds from institutional buyers.",
              ),
              MarketMenuOption(
                title: "Preferential Allotment",
                description:
                    "Preferential Allotment means shares are issued to a selected group at a decided price.",
              ),
            ],
          ),
        ],
      ),
      MarketMenuOption(
        title: "Secondary Market",
        description:
            "The Secondary Market is where already issued shares are traded between investors.",
        children: const [
          MarketMenuOption(
            title: "Exchanges",
            description:
                "Exchanges are platforms where investors buy and sell financial instruments.",
            children: [
              MarketMenuOption(
                title: "BSE",
                description:
                    "Bombay Stock Exchange was established in 1875. Its benchmark index is SENSEX with 30 companies.",
              ),
              MarketMenuOption(
                title: "NSE",
                description:
                    "National Stock Exchange was established in 1992. Its benchmark index is NIFTY 50.",
              ),
              MarketMenuOption(
                title: "MCX",
                description:
                    "Multi Commodity Exchange focuses on commodities like Gold, Silver, Crude Oil, Natural Gas, and Copper.",
              ),
              MarketMenuOption(
                title: "NCDEX",
                description:
                    "National Commodity and Derivatives Exchange focuses on agricultural commodities like Wheat, Chana, Soybean, Cotton, and Turmeric.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Cash Segment",
            description:
                "Cash Segment is used for delivery-based and intraday trading.",
            children: [
              MarketMenuOption(
                title: "Intraday",
                description:
                    "Intraday trading means you buy and sell on the same day.",
              ),
              MarketMenuOption(
                title: "Delivery",
                description:
                    "Delivery trading means shares are held beyond the same day and credited to your demat account.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Futures and Options",
            description:
                "Futures and Options are derivative contracts used for hedging, speculation, and strategy building.",
            children: [
              MarketMenuOption(
                title: "Futures",
                description:
                    "Futures are contracts to buy or sell an asset at a fixed price on a future date.",
              ),
              MarketMenuOption(
                title: "Options",
                description:
                    "Options give the buyer a right, but not an obligation, to buy or sell an asset.",
                children: [
                  MarketMenuOption(
                    title: "Call Option",
                    description:
                        "A Call Option gives the right to buy an asset.",
                  ),
                  MarketMenuOption(
                    title: "Put Option",
                    description:
                        "A Put Option gives the right to sell an asset.",
                  ),
                  MarketMenuOption(
                    title: "European Option",
                    description:
                        "European Options can be exercised only on expiry.",
                  ),
                  MarketMenuOption(
                    title: "American Option",
                    description:
                        "American Options can be exercised any time before expiry.",
                  ),
                ],
              ),
            ],
          ),
          MarketMenuOption(
            title: "Currency Segment",
            description: "Currency Segment allows trading in currency pairs.",
            children: [
              MarketMenuOption(
                title: "USD/INR",
                description:
                    "USD/INR is one of the most traded currency pairs in India.",
              ),
              MarketMenuOption(
                title: "EUR/INR",
                description:
                    "EUR/INR is used to trade Euro against Indian Rupee.",
              ),
              MarketMenuOption(
                title: "GBP/INR",
                description:
                    "GBP/INR is used to trade British Pound against Indian Rupee.",
              ),
              MarketMenuOption(
                title: "JPY/INR",
                description:
                    "JPY/INR is used to trade Japanese Yen against Indian Rupee.",
              ),
            ],
          ),
        ],
      ),
      MarketMenuOption(
        title: "Debt Market",
        description:
            "Debt Market is where governments and companies raise money by issuing debt instruments.",
        children: const [
          MarketMenuOption(
            title: "Government Securities",
            description:
                "Government Securities are issued by the Government or RBI and are considered very low-risk instruments.",
            children: [
              MarketMenuOption(
                title: "Treasury Bills",
                description:
                    "Treasury Bills are short-term government instruments, usually under one year.",
              ),
              MarketMenuOption(
                title: "Dated Securities",
                description:
                    "Dated Securities are long-term government bonds with maturity ranging from 2 to 40 years.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Corporate Bonds",
            description:
                "Corporate Bonds are issued by companies and their risk depends on credit quality.",
            children: [
              MarketMenuOption(
                title: "Bond Ratings",
                description:
                    "Common bond ratings are AAA, AA, A, BBB, BB, B, C, and D.",
              ),
              MarketMenuOption(
                title: "Rating Agencies",
                description:
                    "Major rating agencies in India include CRISIL, ICRA, CARE, and Fitch India.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Debentures",
            description: "Debentures are debt instruments issued by companies.",
            children: [
              MarketMenuOption(
                title: "NCD",
                description:
                    "Non-Convertible Debenture remains a debt instrument and does not convert into equity.",
              ),
              MarketMenuOption(
                title: "CD",
                description:
                    "Convertible Debenture can convert into equity shares later.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Municipal Bonds",
            description:
                "Municipal Bonds are issued by municipal corporations to fund city infrastructure.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Derivatives Market",
        description:
            "Derivatives derive their value from an underlying asset such as stocks, indices, commodities, or currencies.",
        children: const [
          MarketMenuOption(
            title: "Futures",
            description:
                "Futures are compulsory settlement contracts on a fixed future date.",
          ),
          MarketMenuOption(
            title: "Options",
            description:
                "Options provide a right without compulsory obligation to the buyer.",
          ),
          MarketMenuOption(
            title: "Swaps",
            description:
                "Swaps are agreements between two parties to exchange cash flows.",
            children: [
              MarketMenuOption(
                title: "Interest Rate Swap",
                description:
                    "Interest Rate Swap exchanges fixed and floating interest payments.",
              ),
              MarketMenuOption(
                title: "Currency Swap",
                description:
                    "Currency Swap exchanges cash flows in different currencies.",
              ),
              MarketMenuOption(
                title: "Credit Default Swap",
                description: "Credit Default Swap helps manage credit risk.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Forwards",
            description:
                "Forwards are customized over-the-counter derivative contracts and are not exchange regulated.",
          ),
          MarketMenuOption(
            title: "Uses of Derivatives",
            description:
                "Major uses of derivatives are Hedging, Speculation, and Arbitrage.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Commodity Market",
        description:
            "Commodity Market is where physical goods and commodity contracts are traded.",
        children: const [
          MarketMenuOption(
            title: "Precious Metals",
            description:
                "Precious metals include Gold, Silver, Platinum, and Palladium.",
          ),
          MarketMenuOption(
            title: "Base Metals",
            description:
                "Base metals include Copper, Aluminium, Zinc, Nickel, and Lead.",
          ),
          MarketMenuOption(
            title: "Energy",
            description:
                "Energy commodities include Crude Oil, Natural Gas, and Coal.",
          ),
          MarketMenuOption(
            title: "Agricultural Commodities",
            description:
                "Agricultural commodities include spices, oilseeds, grains, cotton, sugar, and pulses.",
            children: [
              MarketMenuOption(
                title: "Spices",
                description:
                    "Spices include Pepper, Cardamom, Turmeric, and Jeera.",
              ),
              MarketMenuOption(
                title: "Oilseeds",
                description: "Oilseeds include Soybean, Mustard, and Castor.",
              ),
              MarketMenuOption(
                title: "Grains",
                description: "Grains include Wheat, Maize, and Barley.",
              ),
              MarketMenuOption(
                title: "Others",
                description:
                    "Other agricultural commodities include Cotton, Sugar, and Chana.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Soft Commodities",
            description: "Soft commodities include Coffee, Cocoa, and Rubber.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Forex Market",
        description:
            "Forex Market is the largest global market for currency exchange.",
        children: const [
          MarketMenuOption(
            title: "Major Pairs",
            description:
                "Major forex pairs include EUR/USD, USD/JPY, GBP/USD, USD/CHF, and AUD/USD.",
          ),
          MarketMenuOption(
            title: "India Specific",
            description:
                "In India, RBI regulates currency trading. Common allowed pairs are USD/INR, EUR/INR, GBP/INR, and JPY/INR.",
          ),
          MarketMenuOption(
            title: "Trading Sessions",
            description:
                "Main forex sessions are Sydney, Tokyo, London, and New York.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Crypto Market",
        description: "Crypto Market deals in digital and virtual assets.",
        children: const [
          MarketMenuOption(
            title: "Layer 1 Coins",
            description:
                "Popular Layer 1 coins include Bitcoin, Ethereum, Solana, and Cardano.",
          ),
          MarketMenuOption(
            title: "Stablecoins",
            description: "Stablecoins include USDT, USDC, and BUSD.",
          ),
          MarketMenuOption(
            title: "DeFi Tokens",
            description:
                "Popular DeFi tokens include Uniswap, Aave, and Compound.",
          ),
          MarketMenuOption(
            title: "NFTs",
            description:
                "NFTs are unique digital assets represented on blockchain.",
          ),
          MarketMenuOption(
            title: "Meme Coins",
            description: "Popular meme coins include Dogecoin and Shiba Inu.",
          ),
          MarketMenuOption(
            title: "India Tax and Status",
            description:
                "In India, crypto is legal but heavily taxed with 30 percent flat tax and 1 percent TDS.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Mutual Fund Market",
        description:
            "Mutual Fund Market pools money from investors and invests through a fund manager.",
        children: const [
          MarketMenuOption(
            title: "Equity Funds",
            description: "Equity Funds invest mainly in shares.",
            children: [
              MarketMenuOption(
                title: "Large Cap",
                description:
                    "Large Cap Funds invest in large established companies.",
              ),
              MarketMenuOption(
                title: "Mid Cap",
                description: "Mid Cap Funds invest in medium-sized companies.",
              ),
              MarketMenuOption(
                title: "Small Cap",
                description:
                    "Small Cap Funds invest in smaller companies with higher growth potential and risk.",
              ),
              MarketMenuOption(
                title: "Multi Cap",
                description:
                    "Multi Cap Funds invest across large, mid, and small cap stocks.",
              ),
              MarketMenuOption(
                title: "Flexi Cap",
                description:
                    "Flexi Cap Funds can dynamically shift across market capitalizations.",
              ),
              MarketMenuOption(
                title: "ELSS",
                description:
                    "ELSS offers tax benefits and invests mainly in equities.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Debt Funds",
            description: "Debt Funds invest in fixed-income instruments.",
            children: [
              MarketMenuOption(
                title: "Liquid Fund",
                description:
                    "Liquid Funds invest in very short-term debt instruments.",
              ),
              MarketMenuOption(
                title: "Short Duration",
                description:
                    "Short Duration Funds invest in short maturity debt papers.",
              ),
              MarketMenuOption(
                title: "Medium Duration",
                description:
                    "Medium Duration Funds invest in medium-term debt instruments.",
              ),
              MarketMenuOption(
                title: "Long Duration",
                description:
                    "Long Duration Funds invest in long-term debt instruments.",
              ),
              MarketMenuOption(
                title: "Gilt Fund",
                description:
                    "Gilt Funds invest primarily in government securities.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Hybrid Funds",
            description: "Hybrid Funds mix equity and debt exposure.",
            children: [
              MarketMenuOption(
                title: "Aggressive Hybrid",
                description:
                    "Aggressive Hybrid Funds have higher equity exposure.",
              ),
              MarketMenuOption(
                title: "Conservative Hybrid",
                description:
                    "Conservative Hybrid Funds have higher debt exposure.",
              ),
              MarketMenuOption(
                title: "Balanced Advantage",
                description:
                    "Balanced Advantage Funds shift between debt and equity based on market conditions.",
              ),
              MarketMenuOption(
                title: "Arbitrage Fund",
                description:
                    "Arbitrage Funds try to capture price differences across markets.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "Index Funds",
            description: "Index Funds passively track an index like Nifty 50.",
          ),
          MarketMenuOption(
            title: "ETFs",
            description:
                "Exchange Traded Funds trade on exchanges like stocks.",
            children: [
              MarketMenuOption(
                title: "Gold ETF",
                description: "Gold ETF gives market-linked exposure to gold.",
              ),
              MarketMenuOption(
                title: "Nifty ETF",
                description: "Nifty ETF tracks the Nifty index.",
              ),
              MarketMenuOption(
                title: "Bank Nifty ETF",
                description:
                    "Bank Nifty ETF tracks banking sector index movements.",
              ),
              MarketMenuOption(
                title: "International ETF",
                description:
                    "International ETF provides exposure to overseas markets.",
              ),
            ],
          ),
          MarketMenuOption(
            title: "SIP",
            description:
                "SIP allows regular investment in mutual funds in small amounts.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Real Estate Market",
        description:
            "Real Estate Market includes direct property investment and listed structures like REITs and InvITs.",
        children: const [
          MarketMenuOption(
            title: "Residential Property",
            description:
                "Residential property includes flats, apartments, villas, and houses.",
          ),
          MarketMenuOption(
            title: "Commercial Property",
            description:
                "Commercial property includes offices, shops, and business spaces.",
          ),
          MarketMenuOption(
            title: "Land",
            description:
                "Land investment refers to plots and undeveloped property assets.",
          ),
          MarketMenuOption(
            title: "REITs",
            description:
                "REIT stands for Real Estate Investment Trust. Listed Indian REITs include Embassy REIT, Mindspace REIT, and Brookfield REIT.",
          ),
          MarketMenuOption(
            title: "InvITs",
            description:
                "Infrastructure Investment Trusts invest in roads, highways, pipelines, and power assets.",
          ),
        ],
      ),
      MarketMenuOption(
        title: "Insurance Market",
        description:
            "Insurance Market includes products that provide risk cover and in some cases investment benefits.",
        children: const [
          MarketMenuOption(
            title: "ULIPs",
            description:
                "Unit Linked Insurance Plans combine insurance and investment.",
          ),
          MarketMenuOption(
            title: "Traditional Plans",
            description:
                "Traditional plans include Endowment Policy, Money Back Policy, and Whole Life plans.",
          ),
          MarketMenuOption(
            title: "Term Insurance",
            description:
                "Term Insurance provides pure life cover with no investment component.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Key Regulators",
        description:
            "Major market regulators in India are SEBI, RBI, IRDAI, and PFRDA.",
        children: [
          MarketMenuOption(
            title: "SEBI",
            description:
                "SEBI regulates the securities market and protects investors.",
          ),
          MarketMenuOption(
            title: "RBI",
            description:
                "RBI regulates banking, currency, and forex-related areas.",
          ),
          MarketMenuOption(
            title: "IRDAI",
            description: "IRDAI regulates the insurance market in India.",
          ),
          MarketMenuOption(
            title: "PFRDA",
            description:
                "PFRDA regulates pension funds and NPS-related activities.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Key Indices",
        description:
            "Indices help track the performance of stock market segments.",
        children: [
          MarketMenuOption(
            title: "Indian Indices",
            description:
                "Major Indian indices include SENSEX, NIFTY 50, NIFTY Bank, NIFTY Midcap 100, and NIFTY Smallcap 100.",
          ),
          MarketMenuOption(
            title: "Global Indices",
            description:
                "Major global indices include S&P 500, Dow Jones, NASDAQ, FTSE 100, Nikkei 225, Hang Seng, and DAX.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Trading Types",
        description:
            "Trading types vary by holding period, speed, and strategy.",
        children: [
          MarketMenuOption(
            title: "Intraday",
            description: "Intraday means buying and selling on the same day.",
          ),
          MarketMenuOption(
            title: "Swing Trading",
            description:
                "Swing Trading generally lasts from a few days to a few weeks.",
          ),
          MarketMenuOption(
            title: "Positional",
            description:
                "Positional Trading usually lasts a few weeks to a few months.",
          ),
          MarketMenuOption(
            title: "Long Term Investing",
            description:
                "Long Term Investing usually means holding for one year or more.",
          ),
          MarketMenuOption(
            title: "Scalping",
            description:
                "Scalping is very fast trading that may last only minutes.",
          ),
          MarketMenuOption(
            title: "Algo Trading",
            description:
                "Algo Trading uses computer programs for automated execution.",
          ),
          MarketMenuOption(
            title: "HFT",
            description:
                "High Frequency Trading executes a large number of trades in microseconds.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Order Types",
        description: "Order types define how and when a trade is executed.",
        children: [
          MarketMenuOption(
            title: "Market Order",
            description:
                "Market Order executes immediately at the best available price.",
          ),
          MarketMenuOption(
            title: "Limit Order",
            description:
                "Limit Order executes only at a specified price or better.",
          ),
          MarketMenuOption(
            title: "Stop Loss",
            description:
                "Stop Loss helps limit downside by triggering an order at a set price.",
          ),
          MarketMenuOption(
            title: "Stop Limit",
            description:
                "Stop Limit combines stop trigger and limit price conditions.",
          ),
          MarketMenuOption(
            title: "GTT",
            description:
                "Good Till Triggered order remains active until the trigger condition is met.",
          ),
          MarketMenuOption(
            title: "AMO",
            description:
                "After Market Order is placed after market hours for next session execution.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Analysis Types",
        description:
            "Different analysis types help investors evaluate opportunities.",
        children: [
          MarketMenuOption(
            title: "Fundamental Analysis",
            description:
                "Fundamental Analysis focuses on company value using tools like PE Ratio, EPS, ROE, Debt Equity, Balance Sheet, and Cash Flow.",
          ),
          MarketMenuOption(
            title: "Technical Analysis",
            description:
                "Technical Analysis focuses on price and volume patterns using indicators like Moving Averages, RSI, MACD, Bollinger Bands, Fibonacci, and Candlestick Patterns.",
          ),
          MarketMenuOption(
            title: "Quantitative Analysis",
            description:
                "Quantitative Analysis uses mathematical models for trading, risk management, and automation.",
          ),
          MarketMenuOption(
            title: "Sentiment Analysis",
            description:
                "Sentiment Analysis studies market mood using news, social media, FII/DII data, and put-call ratio.",
          ),
        ],
      ),
      const MarketMenuOption(
        title: "Download Research Report",
        description:
            "You can use this section to access market outlook, stock recommendations, sector notes, and detailed research reports.",
      ),
    ];
  }

  String _nowTime() => DateFormat('h:mm a').format(DateTime.now());

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final max = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        max,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(max);
    }
  }

  String _typingId() => "typing_${DateTime.now().microsecondsSinceEpoch}";

  void _sendMessage([String? value]) {
    final text = (value ?? _controller.text).trim();
    if (text.isEmpty) return;

    _controller.clear();
    _replyTimer?.cancel();

    final typingId = _typingId();

    setState(() {
      _conversationStarted = true;
      _messages.add(
        ChatMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          role: "user",
          text: text,
          time: _nowTime(),
        ),
      );
      _messages.add(
        ChatMessage(
          id: typingId,
          role: "bot",
          text: "",
          time: _nowTime(),
          cardType: ChatCardType.typing,
        ),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    _replyTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;

      setState(() {
        _messages.removeWhere((m) => m.id == typingId);
      });

      final node = _findNode(text, _mainMenu);

      if (!_conversationStarted || _messages.length <= 1) {
        _showWelcomeAndMainMenu();
        return;
      }

      if (node == null) {
        _showUnknownAndMainMenu();
        return;
      }

      _showNodeResponse(node);
    });
  }

  void _showWelcomeAndMainMenu() {
    setState(() {
      _messages.add(
        ChatMessage(
          id: "welcome_${DateTime.now().microsecondsSinceEpoch}",
          role: "bot",
          text: "Hello Sir 👋\nMay I help you?",
          time: _nowTime(),
        ),
      );
      _messages.add(
        _menuMessage("Choose from the options below", _previewMainMenu),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _showUnknownAndMainMenu() {
    setState(() {
      _messages.add(
        ChatMessage(
          id: "unknown_${DateTime.now().microsecondsSinceEpoch}",
          role: "bot",
          text:
              "I can help you with the complete market structure.\nPlease choose a category from the menu below.",
          time: _nowTime(),
        ),
      );
      _messages.add(
        _menuMessage("Choose from the options below", _previewMainMenu),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  void _showNodeResponse(MarketMenuOption node) {
    final description =
        node.description ?? "Please choose one of the available options below.";

    final hasChildren = node.children.isNotEmpty;

    setState(() {
      _messages.add(
        ChatMessage(
          id: "bot_${DateTime.now().microsecondsSinceEpoch}",
          role: "bot",
          text: description,
          time: _nowTime(),
        ),
      );

      if (hasChildren) {
        final submenu = [
          ...node.children,
          const MarketMenuOption(title: _returnToMainMenu),
        ];

        _messages.add(_menuMessage(node.title, submenu));
      } else {
        _messages.add(
          ChatMessage(
            id: "final_${DateTime.now().microsecondsSinceEpoch}",
            role: "bot",
            text:
                "I hope this helped.\nYou can continue exploring the market structure from the menu below.",
            time: _nowTime(),
          ),
        );

        _messages.add(
          _menuMessage("Choose from the options below", const [
            MarketMenuOption(title: _returnToMainMenu),
            MarketMenuOption(title: _downloadResearchReport),
          ]),
        );
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  ChatMessage _menuMessage(String title, List<MarketMenuOption> options) {
    return ChatMessage(
      id: "menu_${DateTime.now().microsecondsSinceEpoch}",
      role: "bot",
      text: "",
      time: _nowTime(),
      cardType: ChatCardType.menu,
      menuTitle: title,
      menuOptions: options,
    );
  }

  MarketMenuOption? _findNode(String query, List<MarketMenuOption> source) {
    final normalized = _normalize(query);

    for (final item in source) {
      if (_normalize(item.title) == normalized) return item;

      if (item.children.isNotEmpty) {
        final child = _findNode(query, item.children);
        if (child != null) return child;
      }
    }

    if (normalized == _normalize(_returnToMainMenu)) {
      return const MarketMenuOption(title: _returnToMainMenu);
    }

    if (normalized == _normalize(_downloadResearchReport)) {
      return const MarketMenuOption(
        title: _downloadResearchReport,
        description:
            "You can use this section to access market outlook, stock recommendations, sector notes, and detailed research reports.",
      );
    }

    return null;
  }

  String _normalize(String value) {
    return value.toLowerCase().trim().replaceAll("&", "and");
  }

  void _onMenuTap(MarketMenuOption option) {
    if (option.title == _returnToMainMenu) {
      _sendSystemDrivenSelection(
        userText: _returnToMainMenu,
        botText: "You are back in the main menu.",
        title: "Choose from the options below",
        options: _previewMainMenu,
      );
      return;
    }

    if (option.title == "See All Options") {
      _showAllOptionsSheet();
      return;
    }

    _sendMessage(option.title);
  }

  void _sendSystemDrivenSelection({
    required String userText,
    required String botText,
    required String title,
    required List<MarketMenuOption> options,
  }) {
    _replyTimer?.cancel();
    final typingId = _typingId();

    setState(() {
      _messages.add(
        ChatMessage(
          id: "user_${DateTime.now().microsecondsSinceEpoch}",
          role: "user",
          text: userText,
          time: _nowTime(),
        ),
      );
      _messages.add(
        ChatMessage(
          id: typingId,
          role: "bot",
          text: "",
          time: _nowTime(),
          cardType: ChatCardType.typing,
        ),
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    _replyTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;

      setState(() {
        _messages.removeWhere((m) => m.id == typingId);

        _messages.add(
          ChatMessage(
            id: "bot_${DateTime.now().microsecondsSinceEpoch}",
            role: "bot",
            text: botText,
            time: _nowTime(),
          ),
        );

        _messages.add(_menuMessage(title, options));
      });

      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    });
  }

  void _showAllOptionsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 52,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFBDBDBD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(
                            Icons.close,
                            color: Color(0xFF6B7280),
                            size: 26,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            "All Options",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 38),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    itemCount: _mainMenu.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 2),
                    itemBuilder: (context, index) {
                      final item = _mainMenu[index];
                      return InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _onMenuTap(item);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.subdirectory_arrow_left,
                                size: 22,
                                color: Color(0xFF9CA3AF),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white,
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.arrow_back, size: 26, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE8EEF9),
            ),
            child: const Center(
              child: Icon(
                Icons.smart_toy_outlined,
                color: Color(0xFF1D4ED8),
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "AI Chat Bot",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Online",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF16A34A),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () {},
            borderRadius: BorderRadius.circular(20),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.more_vert, size: 24, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextBubble(ChatMessage msg, bool isUser) {
    return Column(
      crossAxisAlignment: isUser
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isUser ? const Color(0xFFD9FDD3) : Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            msg.text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            msg.time,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildTypingBubble() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: const _TypingDots(),
        ),
        const SizedBox(height: 4),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            "typing...",
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard(ChatMessage msg) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Text(
              msg.menuTitle ?? "Choose from the options below",
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ...msg.menuOptions.asMap().entries.map((entry) {
            final index = entry.key;
            final option = entry.value;

            IconData icon;
            if (option.title == "See All Options") {
              icon = Icons.format_list_bulleted_rounded;
            } else if (option.title == _downloadResearchReport) {
              icon = Icons.download_rounded;
            } else if (option.title == _returnToMainMenu) {
              icon = Icons.home_rounded;
            } else {
              icon = Icons.subdirectory_arrow_left;
            }

            return Column(
              children: [
                _buildOptionTile(
                  title: option.title,
                  icon: icon,
                  onTap: () {
                    if (option.title == "See All Options") {
                      _showAllOptionsSheet();
                    } else {
                      _onMenuTap(option);
                    }
                  },
                ),
                if (index != msg.menuOptions.length - 1)
                  const Divider(height: 1, color: Color(0xFFE5E7EB)),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required String title,
    required VoidCallback onTap,
    IconData icon = Icons.subdirectory_arrow_left,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF188754), size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF188754),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: const Color(0xFFF3F0EA),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 50, maxHeight: 110),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
           
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: "Message",
                        border: InputBorder.none,
                        hintStyle: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: _sendMessage,
            borderRadius: BorderRadius.circular(26),
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF00A884),
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy_outlined,
                size: 38,
                color: Color(0xFF1D4ED8),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "AI Chat Bot",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Ask anything about market structure.\nFor example: Primary Market, Forex Market, Mutual Fund Market",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasMessages = _messages.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFEDEDED),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Container(
                color: const Color(0xFFF3F0EA),
                child: hasMessages
                    ? ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final msg = _messages[index];
                          final isUser = msg.role == "user";

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: isUser
                                  ? MainAxisAlignment.end
                                  : MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width *
                                        0.82,
                                  ),
                                  child: Builder(
                                    builder: (_) {
                                      if (msg.cardType == ChatCardType.typing) {
                                        return _buildTypingBubble();
                                      }

                                      if (msg.cardType == ChatCardType.menu) {
                                        return _buildMenuCard(msg);
                                      }

                                      return _buildTextBubble(msg, isUser);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                    : _buildEmptyState(),
              ),
            ),
            _buildInputBar(),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _dotOpacity(int index) {
    final value = (_controller.value * 3);
    final distance = (value - index).abs();
    final opacity = 1.0 - (distance * 0.6);
    return opacity.clamp(0.25, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            return Container(
              margin: EdgeInsets.only(right: index == 2 ? 0 : 6),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(_dotOpacity(index)),
                shape: BoxShape.circle,
              ),
            );
          }),
        );
      },
    );
  }
}
