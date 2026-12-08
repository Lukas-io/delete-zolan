enum DateRangeOption {
  allTime,
  lastWeek,
  lastMonth,
  custom;

  (DateTime, DateTime)? rangeFrom(DateTime now) {
    switch (this) {
      case DateRangeOption.allTime:
      case DateRangeOption.custom:
        return null;
      case DateRangeOption.lastWeek:
        final today = DateTime(now.year, now.month, now.day);
        return (today.subtract(const Duration(days: 7)), today);
      case DateRangeOption.lastMonth:
        final first = DateTime(now.year, now.month - 1, 1);
        return (first, DateTime(now.year, now.month, 0));
    }
  }
}
