import { NextResponse } from 'next/server';
import { query } from '@/lib/db';
import { hashPassword } from '@/lib/auth';

export async function POST(request) {
  try {
    const { fullName, email, password, roleName = 'Analyst', department = null } =
      await request.json();

    if (!fullName || !email || !password) {
      return NextResponse.json(
        { error: 'fullName, email, and password are required.' },
        { status: 400 }
      );
    }

    const existing = await query(
      'SELECT TOP 1 UserID FROM dbo.Users WHERE LOWER(Email) = LOWER(@email)',
      { email: email.trim() }
    );
    if (existing.recordset.length > 0) {
      return NextResponse.json(
        { error: 'An account with this email already exists.' },
        { status: 409 }
      );
    }

    const roleRes = await query(
      'SELECT TOP 1 RoleID, RoleName FROM dbo.Roles WHERE RoleName = @roleName',
      { roleName }
    );
    const roleId = roleRes.recordset[0]?.RoleID ?? null;
    const passwordHash = hashPassword(password);

    const inserted = await query(
      `
      INSERT INTO dbo.Users (FullName, Email, PasswordHash, Role, RoleID, Department, IsActive)
      OUTPUT INSERTED.UserID, INSERTED.FullName, INSERTED.Email, INSERTED.Department, INSERTED.IsActive
      VALUES (@fullName, @email, @passwordHash, @roleName, @roleId, @department, 1)
      `,
      {
        fullName: fullName.trim(),
        email: email.trim(),
        passwordHash,
        roleName,
        roleId,
        department,
      }
    );

    return NextResponse.json(
      { user: { ...inserted.recordset[0], RoleName: roleName } },
      { status: 201 }
    );
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
