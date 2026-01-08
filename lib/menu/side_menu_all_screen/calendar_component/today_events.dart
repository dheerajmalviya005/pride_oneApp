import 'package:flutter/material.dart';
import 'color_calender.dart';
import 'calendar_models.dart';
import 'corporate_calendar_main.dart';

class TodayEvents extends StatelessWidget {
  final List<ResultCalendarItem> items;
  const TodayEvents({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return _buildEmpty();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final itemMap = {
          "stockName": item.stockName,
          "stockShortName": item.stockShortName,
          "company": item.stockName ?? item.stockShortName,
          "type": item.resultType ?? item.eventType,
          "symbol": item.symbol,
          "mcSymbol": item.mcSymbol,
          "scId": item.scId,
          "ltp": item.price,
          "change": item.change,
          "changePct": item.priceChangePercent,
          "date": item.date,
          "announced": item.announced,
          "exDate": item.exDate,
          "exchange": item.exchange,
        };

        return CorporateCalendarMain(
          item: itemMap,
          index: index,
          isLast: index == items.length - 1,
        );
      },
    );
  }

  Widget _buildEmpty() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CalendarColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CalendarColors.border, width: 2),
      ),
      child: Center(
        child: Text(
          "No events for Today.",
          style: TextStyle(
            color: CalendarColors.subText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
