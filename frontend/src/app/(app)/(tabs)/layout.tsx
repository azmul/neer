import { TabBar } from "@/components/tabbar";

/** Tab shell: page content + the persistent bottom navigation. */
export default function TabsLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <div className="flex min-h-dvh flex-col">
      <div className="flex-1 pb-2">{children}</div>
      <TabBar />
    </div>
  );
}
