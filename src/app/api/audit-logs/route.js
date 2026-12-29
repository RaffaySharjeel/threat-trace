import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET() {
  try {
    const result = await query(`
      SELECT TOP 100
        a.AuditLogID,
        a.UserID,
        u.FullName AS UserName,
        a.ActionType,
        a.EntityName,
        a.EntityRecordID,
        a.Details,
        a.CreatedAt
      FROM dbo.AuditLogs a
      INNER JOIN dbo.Users u ON a.UserID = u.UserID
      ORDER BY a.CreatedAt DESC
    `);
    return NextResponse.json({ logs: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
