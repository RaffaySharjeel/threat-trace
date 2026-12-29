import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET(request) {
  try {
    const { searchParams } = new URL(request.url);
    const search = searchParams.get('search') || '';
    const severity = searchParams.get('severity') || '';

    const result = await query(
      `
      SELECT
        ThreatID,
        ThreatName,
        Category,
        Severity,
        Description
      FROM dbo.Threats
      WHERE (@search = N'' OR ThreatName LIKE N'%' + @search + N'%' OR Category LIKE N'%' + @search + N'%' OR Description LIKE N'%' + @search + N'%')
        AND (@severity = N'' OR Severity = @severity)
      ORDER BY ThreatID DESC
      `,
      { search, severity }
    );

    return NextResponse.json({ threats: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}

export async function POST(request) {
  try {
    const body = await request.json();
    const {
      threatName,
      category = 'IP Address',
      severity = 'Medium',
      description = 'Manual Entry',
    } = body;

    if (!threatName || !String(threatName).trim()) {
      return NextResponse.json(
        { error: 'threatName is required.' },
        { status: 400 }
      );
    }

    const result = await query(
      `
      INSERT INTO dbo.Threats (ThreatName, Category, Severity, Description)
      OUTPUT INSERTED.*
      VALUES (@threatName, @category, @severity, @description)
      `,
      {
        threatName: String(threatName).trim(),
        category,
        severity,
        description,
      }
    );

    return NextResponse.json({ threat: result.recordset[0] }, { status: 201 });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
