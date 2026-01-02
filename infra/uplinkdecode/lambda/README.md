# Lambda Directory

This directory previously contained custom Lambda functions for decoding and defragmenting Amazon Sidewalk uplink payloads.

## Architecture Change (v2.0)

As of version 2.0, this application uses **AWS IoT Core Device Location** service for native position resolution, eliminating the need for custom Lambda functions.

### Removed Functions

- **at-decode.py** - Previously decoded uplink payloads and invoked GetPositionEstimate
- **at-defrag.py** - Previously reassembled fragmented Wi-Fi and GNSS payloads

### Current Architecture

Location data now flows through AWS IoT Core Device Location service:

```
Sidewalk Device → IoT Core → Device Location Service → IoT Rule → Backend
```

The IoT Rule `at_uplink_location` automatically transforms position_resolved events into the application's expected format.

## Migration

If you're migrating from v1.x, see [MIGRATION_GUIDE.md](../../MIGRATION_GUIDE.md) for detailed instructions.

## Future Use

This directory is maintained for potential future custom processing needs, though the current architecture does not require any Lambda functions at this layer.
