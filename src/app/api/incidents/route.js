import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET(request) {
  try {
    const { searchParams } = new URL(request.url);
    const status = searchParams.get('status') || '';
    const severity = searchParams.get('severity') || '';

    const result = await query(
      `
      SELECT
        i.IncidentID,
        i.IncidentCode,
        i.Title,
        i.Category,
        i.Severity,
        i.Status,
        i.Description,
        i.ReportedAt,
        i.ResolvedAt,
        creator.FullName AS CreatedBy,
        assignee.FullName AS AssignedTo
      FROM dbo.Incidents i
      INNER JOIN dbo.Users creator ON i.CreatedByUserID = creator.UserID
      LEFT JOIN dbo.Users assignee ON i.AssignedToUserID = assignee.UserID
      WHERE (@status = N'' OR i.Status = @status)
        AND (@severity = N'' OR i.Severity = @severity)
      ORDER BY i.ReportedAt DESC
      `,
      { status, severity }
    );

    return NextResponse.json({ incidents: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}

export async function POST(request) {
  try {
    const body = await request.json();
    const {
      incidentCode,
      createdByUserId = 1,
      assignedToUserId = null,
      title,
      category = 'Security Incident',
      severity = 'Medium',
      status = 'Open',
      description,
    } = body;

    if (!incidentCode || !title || !description) {
      return NextResponse.json(
        { error: 'incidentCode, title, and description are required.' },
        { status: 400 }
      );
    }

    const result = await query(
      `
      INSERT INTO dbo.Incidents (IncidentCode, CreatedByUserID, AssignedToUserID, Title, Category, Severity, Status, Description)
      OUTPUT INSERTED.*
      VALUES (@incidentCode, @createdByUserId, @assignedToUserId, @title, @category, @severity, @status, @description)
      `,
      {
        incidentCode,
        createdByUserId,
        assignedToUserId,
        title,
        category,
        severity,
        status,
        description,
      }
    );

    return NextResponse.json({ incident: result.recordset[0] }, { status: 201 });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
