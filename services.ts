export const services = [
  { slug: "airtime", title: "Airtime", description: "Top up any supported mobile network.", icon: "phone", fields: ["network", "phone", "amount"] },
  { slug: "data", title: "Data bundles", description: "Choose a data plan for your network.", icon: "wifi", fields: ["network", "phone", "plan"] },
  { slug: "electricity", title: "Electricity", description: "Pay supported prepaid or postpaid bills.", icon: "zap", fields: ["disco", "meterType", "meterNumber", "amount"] },
  { slug: "cable-tv", title: "Cable TV", description: "Renew DStv, GOtv and StarTimes subscriptions.", icon: "tv", fields: ["provider", "smartcard", "package"] },
  { slug: "nin", title: "NIN slip", description: "Request authorised NIN slip services.", icon: "id-card", fields: ["fullName", "nin", "phone"] },
  { slug: "bvn", title: "BVN slip", description: "Request authorised BVN slip services.", icon: "file-check", fields: ["fullName", "bvn", "phone"] },
  { slug: "airtime-swap", title: "Airtime swap", description: "Submit an airtime conversion request.", icon: "repeat", fields: ["network", "phone", "amount", "bankDetails"] },
  { slug: "agent", title: "Agent services", description: "Apply to become an Alkairi agent.", icon: "users", fields: ["fullName", "phone", "location"] },
  { slug: "vendor", title: "Vendor services", description: "Apply for vendor access.", icon: "store", fields: ["businessName", "phone", "email"] }
] as const;
export type ServiceSlug = typeof services[number]["slug"];