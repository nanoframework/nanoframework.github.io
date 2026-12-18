# Licensing options when using ChibiOS as the RTOS

## About this document

This document provides a general overview of the licensing options available when using [ChibiOS](https://chibios.org) as the .NET **nanoFramework** RTOS component.
The original guidance was discussed with ChibiOS sales in October 2017. The summary below has been updated against the published licensing information, but has not been reviewed with the rights holder for a particular product. It is not legal advice.

For current terms and your particular situation, consult the [ChibiOS licensing matrix and FAQ](https://www.chibios.org/dokuwiki/doku.php?id=chibios:licensing:start), contact [ChibiOS for a commercial quote](https://www.chibios.org/dokuwiki/doku.php?id=chibios:forms:requestquote), and seek qualified legal advice where appropriate.

## What exactly is being used from ChibiOS in .NET **nanoFramework** firmware

Some .NET **nanoFramework** targets use ChibiOS components, including:

* ChibiOS/HAL, listed under Apache License 2.0 in the ChibiOS licensing matrix.
* ChibiOS/RT, for which the matrix lists GPLv3 and commercial licensing options.

The interpreter also contains a [ChibiOS overlay](https://github.com/nanoframework/nf-interpreter/tree/main/targets/ChibiOS/_nf-overlay). Identify the exact ChibiOS version, components, ports and any changes used in your firmware, and check their applicable license notices. Do not assume every target uses the same components or that all sources are unmodified.

## Can I use ChibiOS freely for my hobby or personal development at home

ChibiOS lists its free and open-source option for evaluation, hobby, learning and open-source projects. Check the licenses for the components and versions you use, including any conditions that apply to distribution.

## Can I use ChibiOS freely if I'm developing a commercial product

Commercial use is possible under an applicable license. ChibiOS describes these options in its [licensing matrix and FAQ](https://www.chibios.org/dokuwiki/doku.php?id=chibios:licensing:start):

* **Open source:** use components under their applicable GPLv3 or Apache 2.0 terms. Understand the obligations for the distributed firmware combination; they are not determined solely by whether you changed ChibiOS sources.
* **Free commercial license:** request a license if eligible. ChibiOS describes it as read-only, with advertising requirements, a limit of 500 deployed cores, and restrictions on some features. Its [request form](https://www.chibios.org/dokuwiki/doku.php?id=chibios:forms:requestlicense) also specifies a single product and other eligibility conditions.
* **Paid commercial license:** request a quote for the components, ports and deployment volume needed. ChibiOS lists several volume options.

Publicizing the use of ChibiOS alone is not a license to modify its sources or distribute a proprietary product. Check the actual license agreement and confirm your intended use with ChibiOS.

## Can I use ChibiOS 'components licensing'

'Components licensing' can cover selected parts of ChibiOS, for example the RT kernel and a processor port. Discuss the available options and terms with [ChibiOS sales](https://www.chibios.org/dokuwiki/doku.php?id=chibios:forms:requestquote).

## What is a 'runtime license'

The 'runtime license' is an option for the use of parts of ChibiOS in software products distributed to third parties. Ask [ChibiOS sales](https://www.chibios.org/dokuwiki/doku.php?id=chibios:forms:requestquote) which license and deployment terms apply to your product.

## What about the .NET **nanoFramework** firmware

The [nanoFramework interpreter](https://github.com/nanoframework/nf-interpreter) is released under the MIT license. That license does not replace the licenses of ChibiOS or other third-party components included in a firmware build; review the combination and its distribution terms.

## What about managed apps (C#) running on .NET **nanoFramework**

Managed C# applications are built separately and loaded for execution by the nanoFramework interpreter. This architectural distinction alone does not determine the licensing obligations for a particular application, firmware combination or distribution. Discuss your deployment and any license questions with the rights holder or qualified counsel.
