
"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  ShieldCheck,
  LayoutDashboard,
  Radar,
  Siren,
  SearchCode,
  Server,
  Users,
  History,
  Settings,
  ChevronRight,
} from "lucide-react";

const navigation = [
  {
    label: "WORKSPACE",
    items: [
      { name: "Dashboard", href: "/dashboard", icon: LayoutDashboard },
      { name: "Threat Intelligence", href: "/threats", icon: Radar },
      { name: "Incidents", href: "/incidents", icon: Siren },
      { name: "Investigations", href: "/investigations", icon: SearchCode },
      { name: "Assets", href: "/assets", icon: Server },
    ],
  },
  {
    label: "ADMINISTRATION",
    items: [
      { name: "Team Management", href: "/team", icon: Users },
      { name: "Audit Logs", href: "/audit-logs", icon: History },
      { name: "Settings", href: "/settings", icon: Settings },
    ],
  },
];

export default function Sidebar() {
  const pathname = usePathname();
  const [user, setUser] = useState(null);

  useEffect(() => {
    let active = true;
    fetch("/api/auth/me")
      .then((res) => (res.ok ? res.json() : null))
      .then((data) => {
        if (active && data?.user) setUser(data.user);
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, [pathname]);

  const displayName = user?.FullName || "Not Signed In";
  const displayRole = user?.RoleName ? `${user.RoleName} Account` : "Guest";
  const initials = displayName
    .split(" ")
    .filter(Boolean)
    .slice(0, 2)
    .map((w) => w[0].toUpperCase())
    .join("") || "TT";

  return (
    <aside className="sidebar">
      {/* Brand */}
      <Link href="/dashboard" className="flex items-center gap-3 mb-10 px-2">
        <div className="w-10 h-10 rounded-xl bg-blue-600 flex items-center justify-center">
          <ShieldCheck size={23} color="white" />
        </div>

        <div>
          <h1 className="text-lg font-bold tracking-wide">
            Threat<span className="text-blue-400">Trace</span>
          </h1>
          <p className="text-[9px] tracking-[2px] text-slate-500">
            THREAT INTELLIGENCE
          </p>
        </div>
      </Link>

      {/* Navigation */}
      <div className="flex-1 space-y-8">
        {navigation.map((section) => (
          <div key={section.label}>
            <p className="text-[10px] font-semibold tracking-[1.5px] text-slate-500 px-3 mb-3">
              {section.label}
            </p>

            <div className="space-y-1">
              {section.items.map((item) => {
                const Icon = item.icon;
                const active =
                  pathname === item.href ||
                  pathname.startsWith(item.href + "/");

                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    className={`flex items-center justify-between px-3 py-3 rounded-lg text-sm transition-colors ${
                      active
                        ? "bg-blue-500/10 text-blue-400 border border-blue-500/20"
                        : "text-slate-400 hover:text-white hover:bg-slate-800/60"
                    }`}
                  >
                    <span className="flex items-center gap-3">
                      <Icon size={18} />
                      {item.name}
                    </span>

                    {active && <ChevronRight size={15} />}
                  </Link>
                );
              })}
            </div>
          </div>
        ))}
      </div>

      {/* Sidebar Footer */}
      <div className="border-t border-slate-800 pt-5">
        <div className="flex items-center gap-3 px-2">
          <div className="w-9 h-9 rounded-full bg-blue-500/20 flex items-center justify-center text-blue-400 text-sm font-bold">
            {initials}
          </div>

          <div>
            <p className="text-sm font-medium">{displayName}</p>
            <p className="text-xs text-slate-500">{displayRole}</p>
          </div>
        </div>
      </div>
    </aside>
  );
}
