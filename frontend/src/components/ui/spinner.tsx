import { Loader2 } from "lucide-react";

import { cn } from "@/lib/utils";

const SIZES = {
  sm: "h-4 w-4",
  md: "h-6 w-6",
  lg: "h-10 w-10",
} as const;

type SpinnerProps = {
  /** Visual size; defaults to the inline-control size. */
  size?: keyof typeof SIZES;
  className?: string;
};

/**
 * Animated loading indicator.
 *
 * Decorative by default: wrap it in a `role="status"` element (PageSpinner and
 * InlineSpinner do this) and give that wrapper a visible or screen-reader label.
 */
export function Spinner({ size = "md", className }: SpinnerProps) {
  return (
    <Loader2
      className={cn("animate-spin", SIZES[size], className)}
      aria-hidden="true"
    />
  );
}
