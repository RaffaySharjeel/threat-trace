import { NextResponse } from 'next/server';
import { query } from '@/lib/db';
import { getSessionUser, hashPassword, verifyPassword } from '@/lib/auth';

export async function GET() {
  try {
    const user = await getSessionUser();
    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }
    return NextResponse.json({ user });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}

export async function PATCH(request) {
  try {
    const user = await getSessionUser();
    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }

    const { fullName, department, currentPassword, newPassword } =
      await request.json();

    if (newPassword) {
      if (!currentPassword) {
        return NextResponse.json(
          { error: 'Current password is required to set a new password.' },
          { status: 400 }
        );
      }
      const pwRes = await query(
        'SELECT PasswordHash FROM dbo.Users WHERE UserID = @userId',
        { userId: user.UserID }
      );
      const valid = verifyPassword(currentPassword, pwRes.recordset[0]?.PasswordHash);
      if (!valid) {
        return NextResponse.json(
          { error: 'Current password is incorrect.' },
          { status: 400 }
        );
      }
      await query(
        'UPDATE dbo.Users SET PasswordHash = @passwordHash WHERE UserID = @userId',
        { passwordHash: hashPassword(newPassword), userId: user.UserID }
      );
    }

    if (fullName !== undefined || department !== undefined) {
      await query(
        `
        UPDATE dbo.Users
        SET FullName = COALESCE(@fullName, FullName),
            Department = COALESCE(@department, Department)
        WHERE UserID = @userId
        `,
        {
          fullName: fullName ? fullName.trim() : null,
          department: department !== undefined ? department : null,
          userId: user.UserID,
        }
      );
    }

    const updated = await getSessionUser();
    return NextResponse.json({ user: updated });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
