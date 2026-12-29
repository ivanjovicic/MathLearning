using MathLearning.Application.DTOs.Cosmetics;

namespace MathLearning.Application.DTOs.Auth;

public record TokenRequest(
    string RefreshToken
);

public record TokenResponse(
    string AccessToken,
    string RefreshToken,
    int ExpiresIn,
    string UserId,
    string Username
);

public record RevokeTokenRequest(
    string RefreshToken
);

public record MobileRegisterRequest(
    string Username,
    string Email,
    string Password,
    string? DisplayName = null,
    string? SchoolName = null,
    string? FacultyName = null
);

public record MobileRegisterResponse(
    bool Success,
    string Message,
    string? Code = null,
    TokenResponse? Tokens = null,
    UserProfileDto? Profile = null
);

public record UserProfileDto(
    string UserId,
    string Username,
    string? DisplayName,
    int Coins,
    int Level,
    int Xp,
    int Streak,
    DateTime CreatedAt,
    string? SchoolName = null,
    string? FacultyName = null,
    string? AvatarUrl = null,
    AvatarAppearanceDto? Appearance = null,
    // Backward compatibility: ID fields kept for older clients
    int? AvatarFrameId = null,
    int? TrailId = null,
    int? AvatarGearId = null,
    int? AnswerEffectId = null,
    int? ProfileBackgroundId = null,
    IReadOnlyList<RareUnlockDto>? RecentRareUnlocks = null,
    // Rich metadata: new clients use this instead of above ID fields
    CosmeticLoadoutDto? CosmeticLoadout = null,
    bool LeaderboardOptIn = true
);
