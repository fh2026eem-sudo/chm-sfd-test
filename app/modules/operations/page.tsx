import { redirect } from "next/navigation";
import { requireChmPermission } from "@/lib/authorization";
import OperationsWorkspace from "./operations-workspace";

export const dynamic = "force-dynamic";

export default async function OperationsPage() {
  const access = await requireChmPermission("operations.read");
  if (!access.ok) {
    if (access.status === 401) redirect("/auth/sign-in");
    redirect("/?error=module_access_denied");
  }
  const branches = access.scope === "all_branches"
    ? (await access.pool.query("SELECT branch_id,branch_name FROM public.chm_branches WHERE is_active=true ORDER BY branch_name")).rows
    : [];
  return <OperationsWorkspace canCreate={await requireChmPermission("operations.create").then(x=>x.ok)} branches={branches} defaultBranchId={access.profile.branch_id} />;
}
