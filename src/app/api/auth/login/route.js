import { NextResponse } from 'next/server';
import { query } from '@/lib/db';
import { COOKIE_NAME, createSessionToken, verifyPassword } from '@/lib/auth';

export async function POST(request) {
  try {
    const { email, password } = await request.json();
    if (!email || !password) {
      return NextResponse.json(
        { error: 'Email and password are required.' },
        { status: 400 }
      );
    }

    const result = await query(
      `
      SELECT
        u.UserID,
        u.FullName,
        u.Email,
        u.PasswordHash,
        u.Department,
        u.IsActive,
        COALESCE(r.RoleName, u.Role, N'Analyst') AS RoleName
      FROM dbo.Users u
      LEFT JOIN dbo.Roles r ON u.RoleID = r.RoleID
      WHERE LOWER(u.Email) = LOWER(@email)
      `,
      { email: email.trim() }
    );

    const user = result.recordset[0];
    if (!user || !verifyPassword(password, user.PasswordHash)) {
      return NextResponse.json(
        { error: 'Invalid email or password.' },
        { status: 401 }
      );
    }

    if (!user.IsActive) {
      return NextResponse.json(
        { error: 'Account is deactivated. Contact an administrator.' },
        { status: 403 }
      );
    }

    await query(
      'UPDATE dbo.Users SET LastLoginAt = SYSUTCDATETIME() WHERE UserID = @userId',
      { userId: user.UserID }
    );

    const token = createSessionToken(user.UserID);
    const response = NextResponse.json({
      user: {
        UserID: user.UserID,
        FullName: user.FullName,
        Email: user.Email,
        Department: user.Department,
        RoleName: user.RoleName,
        IsActive: user.IsActive,
      },
    });

    response.cookies.set(COOKIE_NAME, token, {
      httpOnly: true,
      secure: process.env.NODE_ENV === 'production',
      sameSite: 'lax',
      path: '/',
      maxAge: 60 * 60 * 24 * 7,
    });

    return response;
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
