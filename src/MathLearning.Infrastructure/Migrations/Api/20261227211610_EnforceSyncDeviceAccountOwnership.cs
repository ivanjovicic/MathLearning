using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace MathLearning.Infrastructure.Migrations.Api
{
    /// <inheritdoc />
    public partial class EnforceSyncDeviceAccountOwnership : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddForeignKey(
                name: "FK_DeviceSyncState_AspNetUsers_UserId",
                table: "DeviceSyncState",
                column: "UserId",
                principalTable: "AspNetUsers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_SyncDevices_AspNetUsers_UserId",
                table: "SyncDevices",
                column: "UserId",
                principalTable: "AspNetUsers",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_DeviceSyncState_AspNetUsers_UserId",
                table: "DeviceSyncState");

            migrationBuilder.DropForeignKey(
                name: "FK_SyncDevices_AspNetUsers_UserId",
                table: "SyncDevices");
        }
    }
}
