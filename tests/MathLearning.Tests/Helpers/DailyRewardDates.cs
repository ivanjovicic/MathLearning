using System.Globalization;

namespace MathLearning.Tests.Helpers;

// Daily reward ids name one date ("daily:<yyyy-MM-dd>"). The server accepts yesterday, today and tomorrow (UTC).
public static class DailyRewardDates
{
    public static string Today => KeyOffsetFromToday(0);

    public static string KeyOffsetFromToday(int days)
        => DateOnly.FromDateTime(DateTime.UtcNow).AddDays(days).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
}
