package Alien::OpenCV;

use strict;
use warnings;
use base qw( Alien::Base );
use 5.008004;
use Path::Tiny;
use Text::ParseWords qw(shellwords);

sub share_dir {
    my $self = shift;
    return $self->runtime_prop->{share_dir} if defined $self->runtime_prop->{share_dir};
    my @prefixes = ();
    push @prefixes, $self->runtime_prop->{prefix} if defined $self->runtime_prop->{prefix};
    my @includes = grep { /[\\\/]include[\\\/]?/ } shellwords($self->cflags);
    @includes = map { substr $_, 2 } @includes;#remove -I from the front
    foreach my $inc (@includes) {
        my $parent = path($inc)->parent(1)->stringify;
        if ($parent =~ /include$/) {
            ## on Unix platforms the include directory ends with include/opencv4
            push @prefixes, path($inc)->parent(2)->stringify;
        } else {
            # on Windows mingw/strawberry the include folder ends with include
            push @prefixes, $parent;## mingw/strawberry
        }
    }
    my $result;
    foreach my $prefix (@prefixes) {
        my @share_dirs = (
            ## for Linux
            path($prefix)->child('share', 'opencv4'),
            ## for MacOS MacPorts, both options below
            path($prefix)->child('share', 'data'),
            path($prefix)->child('libexec', 'opencv4', 'share', 'data'),
        );
        foreach my $share_dir (@share_dirs) {
            if (-e $share_dir and -e $share_dir->child('haarcascades')) {
                $result = $share_dir->stringify;
                last;
            }
        }
        last if $result;
    }
    $self->runtime_prop->{share_dir} = $result;
    return $self->runtime_prop->{share_dir};
}

1;

=head1 NAME

Alien::OpenCV - Find or build OpenCV computer vision library

=head1 SYNOPSIS

From L<ExtUtils::MakeMaker>:

 use ExtUtils::MakeMaker;
 use Alien::Base::Wrapper ();

 WriteMakefile(
   Alien::Base::Wrapper->new('Alien::OpenCV')->mm_args2(
     NAME => 'FOO::XS',
     ...
   ),
 );

From L<Module::Build>:

 use Module::Build;
 use Alien::Base::Wrapper qw( Alien::OpenCV !export );
 use Alien::OpenCV;

 my $build = Module::Build->new(
   ...
   configure_requires => {
     'Alien::Base::Wrapper' => '0',
     'Alien::OpenCV' => '0',
     ...
   },
   Alien::Base::Wrapper->mb_args,
   ...
 );

 $build->create_build_script;

From L<Inline::C> / L<Inline::CPP> script:

 use Inline 0.56 with => 'Alien::OpenCV';

From L<Dist::Zilla>

 [@Filter]
 -bundle = @Basic
 -remove = MakeMaker

 [Prereqs / ConfigureRequires]
 Alien::OpenCV = 0

 [MakeMaker::Awesome]
 header = use Alien::Base::Wrapper qw( Alien::OpenCV !export );
 WriteMakefile_arg = Alien::Base::Wrapper->mm_args

From L<FFI::Platypus>:

 use FFI::Platypus;
 use Alien::OpenCV;

 my $ffi = FFI::Platypus->new(
   lib => [ Alien::OpenCV->dynamic_libs ],
 );

=head1 DESCRIPTION

This distribution provides OpenCV so that it can be used by other
Perl distributions that are on CPAN.  It does this by first trying to
detect an existing install of OpenCV on your system.  If found it
will use that.  If it cannot be found, the source code will be downloaded
from the internet and it will be installed in a private share location
for the use of other modules.

=head1 SEE ALSO

=over 4

=item L<OpenCV|https://opencv.org/>

The OpenCV home page.

=item L<Alien>

Documentation on the Alien concept itself.

=item L<Alien::Base>

The base class for this Alien.

=item L<Alien::Build::Manual::AlienUser>

Detailed manual for users of Alien classes.

=back

=cut
