import { NextResponse } from 'next/server';
import { query } from '@/lib/db';
import { getSessionUser } from '@/lib/auth';

export async function GET() {
  try {
    const user = await getSessionUser();
    if (!user) {
      return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });
    }
    if (user.RoleName === 'Reporter') {
      return NextResponse.json({ error: 'Forbidden: Reporter role cannot access Team Management.' }, { status: 403 });
    }

    const result = await query(`
      SELECT
        u.UserID,
        u.FullName,
        u.Email,
        u.Department,
        u.IsActive,
        u.CreatedAt,
        COALESCE(r.RoleName, u.Role, N'Analyst') AS RoleName
      FROM dbo.Users u
      LEFT JOIN dbo.Roles r ON u.RoleID = r.RoleID
      ORDER BY u.CreatedAt DESC
    `);
    return NextResponse.json({ users: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
