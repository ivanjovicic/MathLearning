namespace MathLearning.Application.Helpers;

/// <summary>
/// The name other pupils see for a user on leaderboards, friends, search and public profiles: the
/// nickname (<c>UserProfile.Username</c>) only. <c>DisplayName</c> is never shown to other pupils,
/// and a user id is never shown as a name. The user's own profile is not affected by this helper.
/// </summary>
public static class PublicPupilName
{
    public const string Fallback = "Učenik";

    /// <summary>
    /// Returns the nickname, or <see cref="Fallback"/> when it is empty or equal to the user id
    /// (profiles created by sync and progress flows store the user id as their username).
    /// </summary>
    public static string From(string? userId, string? username)
    {
        var name = username?.Trim();
        if (string.IsNullOrEmpty(name))
        {
            return Fallback;
        }

        if (userId is not null && string.Equals(name, userId, StringComparison.Ordinal))
        {
            return Fallback;
        }

        return name;
    }
}
