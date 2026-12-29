import { NextResponse } from 'next/server';
import { query } from '@/lib/db';

export async function GET() {
  try {
    const result = await query(`
      SELECT
        AssetID,
        AssetCode,
        AssetName,
        AssetType,
        IPAddress,
        OwnerName,
        Criticality,
        Status,
        CreatedAt
      FROM dbo.Assets
      ORDER BY CreatedAt DESC
    `);
    return NextResponse.json({ assets: result.recordset });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}

export async function POST(request) {
  try {
    const body = await request.json();
    const {
      assetCode,
      assetName,
      assetType = 'Server',
      ipAddress = null,
      ownerName = null,
      criticality = 'Medium',
      status = 'Active',
    } = body;

    if (!assetCode || !assetName) {
      return NextResponse.json(
        { error: 'assetCode and assetName are required.' },
        { status: 400 }
      );
    }

    const result = await query(
      `
      INSERT INTO dbo.Assets (AssetCode, AssetName, AssetType, IPAddress, OwnerName, Criticality, Status)
      OUTPUT INSERTED.*
      VALUES (@assetCode, @assetName, @assetType, @ipAddress, @ownerName, @criticality, @status)
      `,
      { assetCode, assetName, assetType, ipAddress, ownerName, criticality, status }
    );

    return NextResponse.json({ asset: result.recordset[0] }, { status: 201 });
  } catch (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
